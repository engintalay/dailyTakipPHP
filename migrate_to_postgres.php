<?php
/**
 * Migration Script: JSON -> PostgreSQL
 * Mevcut JSON verilerini PostgreSQL'e aktarır.
 *
 * Doğrudan çalıştırmak yerine migrate_run.php kullanın:
 *   php migrate_run.php --data-dir=/path/to/data --project=kovusturma
 *
 * Bu dosya migrate_run.php tarafından require edilir; DATA_DIR ve
 * MIGRATION_PROJECT_SLUG dışarıdan tanımlanabilir.
 */

// Load configuration + database functions (PDO backend + JSON helpers)
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/db.php';

if (!defined('DATA_DIR')) {
    define('DATA_DIR', __DIR__ . '/data/');
}
if (!defined('MIGRATION_PROJECT_SLUG')) {
    define('MIGRATION_PROJECT_SLUG', 'kovusturma');
}

echo "=================================================\n";
echo "  dailyTakip v2 - JSON to PostgreSQL Migration\n";
echo "=================================================\n\n";

// Check if database is initialized
if (!db_pdo_init()) {
    echo "ERROR: Veritabanı hazır değil!\n";
    echo "Önce db_init.sh scriptini çalıştırın:\n";
    echo "  sudo ./db_init.sh\n\n";
    exit(1);
}
echo "✓ Veritabanı bağlantısı kuruldu\n";

// Get project ID for migration
$project = db_pdo_get_project_by_slug(MIGRATION_PROJECT_SLUG);
if (!$project) {
    echo "ERROR: '" . MIGRATION_PROJECT_SLUG . "' slug'lu proje bulunamadı!\n";
    echo "db_init.sh scriptini çalıştırarak varsayılan projeyi oluşturun.\n\n";
    exit(1);
}
$project_id = $project['id'];

// KRITIK: db_pdo_* yardimcilari aktif projeyi $_SESSION['project_id'] uzerinden
// okur. CLI'da session bos oldugu icin varsayilan 1'e duser; bu yuzden acikca set et.
$_SESSION['project_id'] = (int)$project_id;

echo "✓ Proje bulundu: {$project['name']} (ID: $project_id)\n\n";

$pdo = db_pdo_connect();
$pdo->beginTransaction();

try {

// ============================================
// 1. Migrate Users
// ============================================
echo "[1/11] Kullanıcılar aktarılıyor...\n";
$migrated_users = 0;
$users = loadJson(DATA_DIR . 'users.json');
foreach ($users as $user) {
    // Rol map: ADMIN -> COORDINATOR, MEMBER -> MEMBER, VIEWER -> VIEWER
    $roleMap = [
        'ADMIN' => 'COORDINATOR',
        'MEMBER' => 'MEMBER',
        'VIEWER' => 'VIEWER'
    ];
    $newRole = isset($roleMap[$user['role']]) ? $roleMap[$user['role']] : 'MEMBER';

    // global_role: COORDINATOR ve üstü için SUPER_ADMIN veya NULL
    $globalRole = ($newRole === 'COORDINATOR') ? 'COORDINATOR' : null;

    $existing = db_pdo_get_user_by_id($user['id']);
    if (!$existing) {
        db_pdo_create_user(
            $user['id'],
            $user['name'],
            $user['email'],
            $user['password_hash'],
            $globalRole
        );
        // is_active ve created_at degerlerini eski JSON'dan koru
        db_pdo_query(
            "UPDATE users SET is_active = ?, created_at = ? WHERE id = ?",
            [
                !empty($user['is_active']) ? 1 : 0,
                !empty($user['created_at']) ? $user['created_at'] : date('Y-m-d H:i:s'),
                $user['id']
            ]
        );
        echo "  ✓ Kullanıcı eklendi: {$user['name']}\n";
        $migrated_users++;
    } else {
        echo "  ! Kullanıcı zaten mevcut: {$user['name']}\n";
    }
}
echo "  Toplam: $migrated_users yeni kullanıcı\n\n";

// ============================================
// 2. Create project member entries
// ============================================
echo "[2/11] Proje üyeleri oluşturuluyor...\n";
$memberRoleMap = [
    'ADMIN' => 'COORDINATOR',
    'MEMBER' => 'MEMBER',
    'VIEWER' => 'VIEWER'
];

// Get all project members
$existingMembers = db_pdo_query(
    "SELECT user_id FROM project_members WHERE project_id = ?",
    [$project_id]
)->fetchAll(PDO::FETCH_COLUMN);

foreach ($users as $user) {
    if (!in_array($user['id'], $existingMembers)) {
        $newRole = isset($memberRoleMap[$user['role']]) ? $memberRoleMap[$user['role']] : 'MEMBER';
        db_pdo_query(
            "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
            [$project_id, $user['id'], $newRole]
        );
        echo "  ✓ Üyelik eklendi: {$user['name']}\n";
    }
}
echo "  ✓ Proje üyelikleri tamamlandı\n\n";

// ============================================
// 3. Migrate Daily Notes
// ============================================
echo "[3/11] Günlük notlar aktarılıyor...\n";
$migrated_notes = 0;
$notes = loadJson(DATA_DIR . 'daily_notes.json');
foreach ($notes as $note) {
    $existing = db_pdo_get_daily_note_by_id($note['id']);
    if (!$existing) {
        $files = is_string($note['files']) ? $note['files'] : json_encode($note['files']);
        $tags = isset($note['tags']) && is_array($note['tags']) ? implode(', ', $note['tags']) : (isset($note['tags']) ? $note['tags'] : '');
        db_pdo_query(
            "INSERT INTO daily_notes
             (id, project_id, user_id, date, content, tags, jira_link, files, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $note['id'],
                $project_id,
                $note['user_id'],
                $note['date'],
                $note['content'],
                $tags,
                isset($note['jira_link']) ? $note['jira_link'] : '',
                $files,
                !empty($note['created_at']) ? $note['created_at'] : date('Y-m-d H:i:s')
            ]
        );
        $migrated_notes++;
    }
}
echo "  ✓ $migrated_notes günlük not aktarıldı\n\n";

// ============================================
// 4. Migrate Daily Statuses
// ============================================
echo "[4/11] Günlük durumlar aktarılıyor...\n";
$migrated_statuses = 0;
$statuses = loadJson(DATA_DIR . 'daily_statuses.json');
foreach ($statuses as $status) {
    $existing = db_pdo_get_daily_status_by_user_and_date($status['user_id'], $status['date']);
    if (!$existing) {
        db_pdo_query(
            "INSERT INTO daily_statuses
             (id, user_id, date, type, note, project_id, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?)",
            [
                $status['id'],
                $status['user_id'],
                $status['date'],
                $status['type'],
                isset($status['note']) ? $status['note'] : '',
                $project_id,
                !empty($status['created_at']) ? $status['created_at'] : date('Y-m-d H:i:s')
            ]
        );
        $migrated_statuses++;
    }
}
echo "  ✓ $migrated_statuses günlük durum aktarıldı\n\n";

// ============================================
// 5. Migrate Attendances
// ============================================
echo "[5/11] Katılımlar aktarılıyor...\n";
$migrated_attendances = 0;
$attendances = loadJson(DATA_DIR . 'attendances.json');
foreach ($attendances as $attendance) {
    $existing = db_pdo_get_attendance_by_user_and_date($attendance['user_id'], $attendance['date']);
    if (!$existing) {
        db_pdo_query(
            "INSERT INTO attendances
             (id, user_id, date, present, note, project_id, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?)",
            [
                $attendance['id'],
                $attendance['user_id'],
                $attendance['date'],
                // PDO boolean false'u "" olarak gonderir; PG 0/1 kabul eder.
                !empty($attendance['present']) ? 1 : 0,
                isset($attendance['note']) ? $attendance['note'] : '',
                $project_id,
                !empty($attendance['created_at']) ? $attendance['created_at'] : date('Y-m-d H:i:s')
            ]
        );
        $migrated_attendances++;
    }
}
echo "  ✓ $migrated_attendances katılımı aktarıldı\n\n";

// ============================================
// 6. Migrate Todos
// ============================================
echo "[6/11] Görevler aktarılıyor...\n";
$migrated_todos = 0;
$todos = loadJson(DATA_DIR . 'todos.json');
$todoParentUpdates = array();
foreach ($todos as $todo) {
    $existing = db_pdo_get_todo_by_id($todo['id']);
    if (!$existing) {
        // parent_id FK'si henuz eklenmemis olabilir; once NULL yaz, sonra guncelle.
        $parent_id = !empty($todo['parent_id']) ? $todo['parent_id'] : null;
        // Legacy status DONE -> v2 COMPLETED
        $status = ($todo['status'] === 'DONE') ? 'COMPLETED' : $todo['status'];
        $due_date = !empty($todo['due_date']) ? $todo['due_date'] : null;
        db_pdo_query(
            "INSERT INTO todos
             (id, project_id, parent_id, title, description, creator_id, assigned_to, status, priority, due_date, created_at, updated_at, completed_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $todo['id'],
                $project_id,
                null,
                $todo['title'],
                isset($todo['description']) ? $todo['description'] : '',
                $todo['creator_id'],
                $todo['assigned_to'],
                $status,
                $todo['priority'],
                $due_date,
                !empty($todo['created_at']) ? $todo['created_at'] : date('Y-m-d H:i:s'),
                !empty($todo['updated_at']) ? $todo['updated_at'] : (!empty($todo['created_at']) ? $todo['created_at'] : date('Y-m-d H:i:s')),
                !empty($todo['completed_at']) ? $todo['completed_at'] : null
            ]
        );
        if ($parent_id !== null) {
            $todoParentUpdates[$todo['id']] = $parent_id;
        }
        $migrated_todos++;
    }
}
// Ikinci gecis: parent_id baglantilari
foreach ($todoParentUpdates as $todoId => $parentId) {
    db_pdo_query("UPDATE todos SET parent_id = ? WHERE id = ?", [$parentId, $todoId]);
}
echo "  ✓ $migrated_todos görev aktarıldı\n\n";

// ============================================
// 7. Migrate On-Call Team
// ============================================
echo "[7/11] Nöbet ekibi aktarılıyor...\n";
$oncall = loadJson(DATA_DIR . 'on_call.json');

$validTeam = array();
$skippedTeam = 0;
$teamList = isset($oncall['team']) && is_array($oncall['team']) ? $oncall['team'] : array();
foreach ($teamList as $teamUserId) {
    $userCheck = db_pdo_get_user_by_id($teamUserId);
    if ($userCheck) {
        $validTeam[] = $teamUserId;
    } else {
        $skippedTeam++;
    }
}
db_pdo_set_on_call_team($validTeam);
if ($skippedTeam > 0) {
    echo "  ! $skippedTeam geçersiz kullanıcı ID'si atlandı (ekipte değil)\n";
}
echo "  ✓ Nöbet ekibi güncellendi\n\n";

// ============================================
// 8. Migrate On-Call Assignments
// ============================================
echo "[8/11] Nöbet atamaları aktarılıyor...\n";
$migrated_oncall = 0;
$skippedOnCall = 0;
$assignments = isset($oncall['assignments']) && is_array($oncall['assignments']) ? $oncall['assignments'] : array();
foreach ($assignments as $assignment) {
    $userCheck = db_pdo_get_user_by_id($assignment['user_id']);
    if (!$userCheck) {
        $skippedOnCall++;
        continue;
    }
    $existing = db_pdo_get_on_call_assignment($assignment['date']);
    if (!$existing) {
        db_pdo_set_on_call_assignment($assignment['date'], $assignment['user_id']);
        $migrated_oncall++;
    }
}
if ($skippedOnCall > 0) {
    echo "  ! $skippedOnCall geçersiz kullanıcı ID'si atlandı (kullanıcı bulunamadı)\n";
}
echo "  ✓ $migrated_oncall nöbet ataması aktarıldı\n\n";

// ============================================
// 9. Migrate Holidays
// ============================================
echo "[9/11] Tatiller aktarılıyor...\n";
$migrated_holidays = 0;
$holidays = loadJson(DATA_DIR . 'holidays.json');
foreach ($holidays as $holiday) {
    $existing = db_pdo_get_holiday($holiday['date']);
    if (!$existing) {
        // Eski JSON'da is_half_day yok; varsayilan false.
        $isHalfDay = !empty($holiday['is_half_day']);
        db_pdo_save_holiday($holiday['date'], $holiday['name'], false, $isHalfDay);
        $migrated_holidays++;
    }
}
echo "  ✓ $migrated_holidays tatile aktarıldı\n\n";

// ============================================
// 10. Migrate Jira Tasks
// ============================================
echo "[10/11] Jira görevleri aktarılıyor...\n";
$migrated_jira = 0;
$jira_tasks = loadJson(DATA_DIR . 'jira_tasks.json');
foreach ($jira_tasks as $task) {
    $existing = db_pdo_get_jira_task_by_id($task['id']);
    if (!$existing) {
        db_pdo_save_jira_task([
            'id' => $task['id'],
            'jira_link' => $task['jira_link'],
            'title' => $task['title'],
            'priority' => $task['priority'],
            'assigned_to' => isset($task['assigned_to']) ? $task['assigned_to'] : '',
            'assigned_at' => isset($task['assigned_at']) ? $task['assigned_at'] : '',
            'status' => $task['status'],
            'created_by' => $task['created_by']
        ]);
        // created_at degerini koru
        if (!empty($task['created_at'])) {
            db_pdo_query("UPDATE jira_tasks SET created_at = ? WHERE id = ?", [$task['created_at'], $task['id']]);
        }
        $migrated_jira++;
    }
}
echo "  ✓ $migrated_jira Jira görevi aktarıldı\n\n";

// ============================================
// 11. Migrate Evaluations
// ============================================
echo "[11/11] Değerlendirmeler aktarılıyor...\n";
$migrated_evaluations = 0;

// First, migrate evaluation periods
$periods = loadJson(DATA_DIR . 'evaluation_periods.json');
foreach ($periods as $period) {
    $existing = db_pdo_get_evaluation_period_by_id($period['id']);
    if (!$existing) {
        db_pdo_create_evaluation_period(
            $period['id'],
            $period['name'],
            $period['start_date'],
            $period['end_date']
        );
        if (!empty($period['created_at'])) {
            db_pdo_query("UPDATE evaluation_periods SET created_at = ? WHERE id = ?", [$period['created_at'], $period['id']]);
        }
    }
}

// Then, migrate evaluation criteria
$criteria = loadJson(DATA_DIR . 'evaluation_criteria.json');
foreach ($criteria as $criterion) {
    $existing = db_pdo_get_evaluation_criterion_by_id($criterion['id']);
    if (!$existing) {
        db_pdo_create_evaluation_criterion(
            $criterion['id'],
            $criterion['name'],
            isset($criterion['description']) ? $criterion['description'] : '',
            $criterion['weight']
        );
        if (!empty($criterion['created_at'])) {
            db_pdo_query("UPDATE evaluation_criteria SET created_at = ? WHERE id = ?", [$criterion['created_at'], $criterion['id']]);
        }
    }
}

// Finally, migrate evaluations
$evaluations = loadJson(DATA_DIR . 'evaluations.json');
foreach ($evaluations as $evaluation) {
    $existing = db_pdo_get_evaluation_by_id($evaluation['id']);
    if (!$existing) {
        $scores = is_string($evaluation['scores']) ? $evaluation['scores'] : json_encode($evaluation['scores']);
        $evaluated_at = !empty($evaluation['evaluated_at']) ? $evaluation['evaluated_at'] : date('Y-m-d H:i:s');
        $created_at = !empty($evaluation['created_at']) ? $evaluation['created_at'] : $evaluated_at;
        db_pdo_query(
            "INSERT INTO evaluations
             (id, project_id, user_id, period_id, scores, notes, evaluated_at, created_at)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $evaluation['id'],
                $project_id,
                $evaluation['user_id'],
                $evaluation['period_id'],
                $scores,
                isset($evaluation['notes']) ? $evaluation['notes'] : '',
                $evaluated_at,
                $created_at
            ]
        );
        $migrated_evaluations++;
    }
}
echo "  ✓ $migrated_evaluations değerlendirme aktarıldı\n\n";

    $pdo->commit();
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    echo "\nERROR: Migration başarısız, tüm değişiklikler geri alındı.\n";
    echo "  " . $e->getMessage() . "\n\n";
    exit(1);
}

// ============================================
// Summary
// ============================================
echo "=================================================\n";
echo "  ✓ MIGRASYON TAMAMLANDI!\n";
echo "=================================================\n";
echo "\nAktarılan veriler:\n";
echo "  - Kullanıcılar: $migrated_users\n";
echo "  - Proje üyeleri: " . count($users) . "\n";
echo "  - Günlük notlar: $migrated_notes\n";
echo "  - Günlük durumlar: $migrated_statuses\n";
echo "  - Katılımlar: $migrated_attendances\n";
echo "  - Görevler: $migrated_todos\n";
echo "  - Nöbet atamaları: $migrated_oncall\n";
echo "  - Tatiller: $migrated_holidays\n";
echo "  - Jira görevleri: $migrated_jira\n";
echo "  - Değerlendirmeler: $migrated_evaluations\n";
echo "\nProjeye aktarılan veriler için: " . MIGRATION_PROJECT_SLUG . "\n";
echo "\n=================================================\n";
