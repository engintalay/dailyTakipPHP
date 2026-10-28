<?php
/**
 * Migration Script: JSON -> PostgreSQL
 * Mevcut JSON verilerini PostgreSQL'e aktarır
 */

// Load configuration + database functions (PDO backend + JSON helpers)
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/db.php';

define('DATA_DIR', __DIR__ . '/data/');

// Configuration
define('MIGRATION_PROJECT_SLUG', 'kovusturma'); // Mevcut veriler bu projeye aktarılacak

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
    echo "ERROR: '$MIGRATION_PROJECT_SLUG' slug'lu proje bulunamadı!\n";
    echo "db_init.sh scriptini çalıştırarak varsayılan projeyi oluşturun.\n\n";
    exit(1);
}
$project_id = $project['id'];
echo "✓ Proje bulundu: {$project['name']} (ID: $project_id)\n\n";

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
        db_pdo_query(
            "INSERT INTO daily_notes 
             (id, project_id, user_id, date, content, tags, jira_link, files) 
             VALUES (?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $note['id'],
                $project_id,
                $note['user_id'],
                $note['date'],
                $note['content'],
                $note['tags'],
                $note['jira_link'],
                $files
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
             (id, user_id, date, type, note, project_id)
             VALUES (?, ?, ?, ?, ?, ?)",
            [
                generateId(),
                $status['user_id'],
                $status['date'],
                $status['type'],
                $status['note'],
                $project_id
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
             (id, user_id, date, present, note, project_id)
             VALUES (?, ?, ?, ?, ?, ?)",
            [
                generateId(),
                $attendance['user_id'],
                $attendance['date'],
                $attendance['present'],
                $attendance['note'],
                $project_id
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
foreach ($todos as $todo) {
    $existing = db_pdo_get_todo_by_id($todo['id']);
    if (!$existing) {
        $parent_id = !empty($todo['parent_id']) ? $todo['parent_id'] : null;
        // Legacy status DONE -> v2 COMPLETED
        $status = ($todo['status'] === 'DONE') ? 'COMPLETED' : $todo['status'];
        $due_date = !empty($todo['due_date']) ? $todo['due_date'] : null;
        db_pdo_query(
            "INSERT INTO todos
             (id, project_id, parent_id, title, description, creator_id, assigned_to, status, priority, due_date)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
            [
                $todo['id'],
                $project_id,
                $parent_id,
                $todo['title'],
                $todo['description'],
                $todo['creator_id'],
                $todo['assigned_to'],
                $status,
                $todo['priority'],
                $due_date
            ]
        );
        $migrated_todos++;
    }
}
echo "  ✓ $migrated_todos görev aktarıldı\n\n";

// ============================================
// 7. Migrate On-Call Team
// ============================================
echo "[7/11] Nöbet ekibi aktarılıyor...\n";
$oncall = loadJson(DATA_DIR . 'on_call.json');

$validTeam = array();
$skippedTeam = 0;
foreach ($oncall['team'] as $teamUserId) {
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
foreach ($oncall['assignments'] as $assignment) {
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
        db_pdo_save_holiday($holiday['date'], $holiday['name'], false);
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
            'assigned_to' => $task['assigned_to'],
            'assigned_at' => $task['assigned_at'],
            'status' => $task['status'],
            'created_by' => $task['created_by']
        ]);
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
            $criterion['description'],
            $criterion['weight']
        );
    }
}

// Finally, migrate evaluations
$evaluations = loadJson(DATA_DIR . 'evaluations.json');
foreach ($evaluations as $evaluation) {
    $existing = db_pdo_get_evaluation_by_id($evaluation['id']);
    if (!$existing) {
        $scores = is_string($evaluation['scores']) ? $evaluation['scores'] : json_encode($evaluation['scores']);
        $evaluated_at = !empty($evaluation['evaluated_at']) ? $evaluation['evaluated_at'] : date('Y-m-d H:i:s');
        db_pdo_query(
            "INSERT INTO evaluations
             (id, project_id, user_id, period_id, scores, notes, evaluated_at)
             VALUES (?, ?, ?, ?, ?, ?, ?)",
            [
                $evaluation['id'],
                $project_id,
                $evaluation['user_id'],
                $evaluation['period_id'],
                $scores,
                $evaluation['notes'],
                $evaluated_at
            ]
        );
        $migrated_evaluations++;
    }
}
echo "  ✓ $migrated_evaluations değerlendirme aktarıldı\n\n";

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
echo "  - Katılımlar: " . count($attendances) . "\n";
echo "  - Görevler: $migrated_todos\n";
echo "  - Nöbet atamaları: $migrated_oncall\n";
echo "  - Tatiller: $migrated_holidays\n";
echo "  - Jira görevleri: $migrated_jira\n";
echo "  - Değerlendirmeler: $migrated_evaluations\n";
echo "\nProjeye aktarılan veriler için: " . MIGRATION_PROJECT_SLUG . "\n";
echo "\nSonraki adımlar:\n";
echo "1. config.php dosyasını PostgreSQL için güncelle\n";
echo "2. includes/db.php dosyasını PDO wrapper için güncelle\n";
echo "3. Migration doğrulaması için /pages/admin/status-report.php sayfasını ziyaret et\n";
echo "\n=================================================\n";
