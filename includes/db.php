<?php
/**
 * Database backend selector for dailyTakip
 *
 * DB_TYPE = 'pgsql'  -> PostgreSQL (PDO) backend, legacy function names preserved
 * otherwise         -> legacy JSON file backend (db_json.php)
 */

require_once __DIR__ . '/../config.php';

if (!defined('DB_TYPE') || DB_TYPE !== 'pgsql') {
    require_once __DIR__ . '/db_json.php';
    return;
}

/* =====================================================================
 * Shared JSON helpers (still used by migration + unicodeJsonEncode)
 * ===================================================================== */

function _unicodeJsonReplace($m) {
    return html_entity_decode("&#" . hexdec($m[1]) . ";", ENT_COMPAT, "UTF-8");
}

function unicodeJsonEncode($data, $pretty = false) {
    $json = json_encode($data);
    if (!$json) return '[]';
    $json = preg_replace_callback('/\\\\u([0-9a-f]{4})/i', '_unicodeJsonReplace', $json);
    if (!$pretty) return $json;

    $result = '';
    $indent = 0;
    $len = strlen($json);
    $inStr = false;
    $esc = false;
    for ($i = 0; $i < $len; $i++) {
        $c = $json[$i];
        if ($esc) { $result .= $c; $esc = false; continue; }
        if ($c == '"' && !$inStr) $inStr = true;
        elseif ($c == '"' && $inStr) $inStr = false;
        elseif ($c == '\\' && $inStr) $esc = true;
        if (!$inStr) {
            if ($c == '{' || $c == '[') {
                $result .= $c . "\n" . str_repeat('  ', ++$indent);
                continue;
            }
            if ($c == '}' || $c == ']') {
                $result .= "\n" . str_repeat('  ', --$indent) . $c;
                continue;
            }
            if ($c == ',') {
                $result .= ",\n" . str_repeat('  ', $indent);
                continue;
            }
            if ($c == ':') {
                $result .= ': ';
                continue;
            }
        }
        $result .= $c;
    }
    return $result;
}

function loadJson($file) {
    if (!file_exists($file)) return array();
    $content = file_get_contents($file);
    if (empty($content)) return array();
    $data = json_decode($content, true);
    return is_array($data) ? $data : array();
}

function saveJson($file, $data) {
    $ret = file_put_contents($file, unicodeJsonEncode($data, true));
    if ($ret !== false) {
        @chmod($file, 0666);
    }
    return $ret;
}

/* =====================================================================
 * PDO backend
 * ===================================================================== */

require_once __DIR__ . '/db_pdo.php';

function db() {
    return db_pdo_connect();
}

function initDatabase() {
    try {
        return db_pdo_init();
    } catch (Exception $e) {
        error_log('initDatabase: ' . $e->getMessage());
        return false;
    }
}

function seedDefaultUsers() {
    // PostgreSQL backend: seeding is handled by db_init.sh + migration.
    return true;
}

function generateId() {
    return db_pdo_new_id();
}

function passwordHash($password) {
    return password_hash($password, PASSWORD_BCRYPT, array('cost' => 12));
}

function verifyPassword($password, $hash) {
    return password_verify($password, $hash);
}

/* ---------------------------- role helpers ------------------------- */

function _pdo_global_role($role) {
    if ($role === 'ADMIN') return 'COORDINATOR';
    if (in_array($role, array('SUPER_ADMIN', 'PROJECT_MANAGER', 'COORDINATOR'), true)) return $role;
    return null;
}

function _pdo_member_role($role) {
    if ($role === 'ADMIN') return 'COORDINATOR';
    if (in_array($role, array('PROJECT_MANAGER', 'COORDINATOR', 'MEMBER', 'VIEWER'), true)) return $role;
    return 'MEMBER';
}

/* ------------------------------ users ------------------------------ */

function getUserById($id) {
    return db_pdo_get_user_by_id($id);
}

function getUserByEmail($email) {
    return db_pdo_get_user_by_email($email);
}

/**
 * Aktif projedeki kullanici rolu (global_role yoksa project_members).
 */
function _pdo_current_role() {
    static $cached = null;
    if ($cached !== null) return $cached;
    if (!function_exists('db_pdo_fetch') || empty($_SESSION['user_id'])) return null;
    $u = db_pdo_fetch(
        "SELECT global_role FROM users WHERE id = ?",
        array($_SESSION['user_id'])
    );
    if ($u && !empty($u['global_role'])) {
        $cached = $u['global_role'];
        return $cached;
    }
    try {
        $m = db_pdo_fetch(
            "SELECT role FROM project_members WHERE project_id = ? AND user_id = ?",
            array(db_pdo_get_project_id(), $_SESSION['user_id'])
        );
    } catch (Exception $e) {
        $m = null;
    }
    $cached = $m ? $m['role'] : 'MEMBER';
    return $cached;
}

function getAllUsersGlobal($activeOnly = true) {
    $users = db_pdo_get_all_users($activeOnly);

    // SUPER_ADMIN hesaplarini yalnizca SUPER_ADMIN gorebilir.
    if (!empty($_SESSION['user_id'])) {
        if (_pdo_current_role() !== 'SUPER_ADMIN') {
            $visible = array();
            foreach ($users as $u) {
                if (!empty($u['global_role']) && $u['global_role'] === 'SUPER_ADMIN') continue;
                $visible[] = $u;
            }
            $users = $visible;
        }
    }
    return $users;
}

function getAllUsers($activeOnly = true) {
    $users = db_pdo_get_project_users($activeOnly);

    // SUPER_ADIM GORUNURLUGU: SUPER_ADMIN hesaplarini yalnizca SUPER_ADMIN
    // gorebilir. Koordinator, yonetici ve diger roller super admin hesaplarini
    // hicbir liste/gorunumde gormez (kullanici secimi, degerlendirme, raporlar...).
    if (!empty($_SESSION['user_id'])) {
        if (_pdo_current_role() !== 'SUPER_ADMIN') {
            $visible = array();
            foreach ($users as $u) {
                if (!empty($u['global_role']) && $u['global_role'] === 'SUPER_ADMIN') continue;
                $visible[] = $u;
            }
            $users = $visible;
        }
    }

    // KOORDINATOR (yonetici degil): yalnizca kendi ekibini + kendini gorur.
    // Boylece tum ekranlar (daily, attendance, todos, oncall, raporlar,
    // degerlendirme, API'ler) merkezi olarak kapsamli olur.
    if (!empty($_SESSION['user_id'])) {
        $role = _pdo_current_role();
        if ($role === 'COORDINATOR' || $role === 'ADMIN') {
            $teamIds = array($_SESSION['user_id'] => true);
            if (function_exists('db_pdo_get_coordinator_team')) {
                foreach (db_pdo_get_coordinator_team($_SESSION['user_id']) as $t) {
                    $teamIds[$t['id']] = true;
                }
            }
            $scoped = array();
            foreach ($users as $u) {
                if (isset($teamIds[$u['id']])) $scoped[] = $u;
            }
            $users = $scoped;
        }
    }

    return $users;
}

function createUser($name, $email, $password, $role = 'MEMBER', $userType = 'PROGRAMMER', $coordinatorId = null) {
    $email = strtolower(trim($email));
    if (getUserByEmail($email)) {
        return array('error' => 'Bu e-posta zaten kayıtlı');
    }

    $validTypes = array('PROGRAMMER', 'ANALYST', 'OTHER');
    if (!in_array($userType, $validTypes, true)) {
        $userType = 'PROGRAMMER';
    }

    $id = generateId();
    $user = db_pdo_create_user($id, $name, $email, passwordHash($password), _pdo_global_role($role), $userType);

    if ($role !== 'SUPER_ADMIN') {
        db_pdo_query(
            "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
            array(db_pdo_get_project_id(), $id, _pdo_member_role($role))
        );
        // Ekip liderligi atamasi (koordinator eklediyse)
        if ($coordinatorId) {
            db_pdo_set_user_coordinator($coordinatorId, $id);
        }
    }

    return getUserById($id);
}

/* --------------------------- coordinator teams --------------------------- */

function getCoordinatorTeam($coordinatorId = null) {
    if ($coordinatorId === null) {
        $coordinatorId = getEffectiveUserId();
    }
    if (!$coordinatorId || !function_exists('db_pdo_get_coordinator_team')) {
        return array();
    }
    return db_pdo_get_coordinator_team($coordinatorId);
}

function getUserCoordinator($userId) {
    if (!function_exists('db_pdo_get_user_coordinator')) return null;
    return db_pdo_get_user_coordinator($userId);
}

function isCoordinatorOf($coordinatorId, $userId) {
    if (!function_exists('db_pdo_is_coordinator_of')) return false;
    return db_pdo_is_coordinator_of($coordinatorId, $userId);
}

function setUserCoordinator($coordinatorId, $managerUserId) {
    if (!function_exists('db_pdo_set_user_coordinator')) return false;
    return db_pdo_set_user_coordinator($coordinatorId, $managerUserId);
}

function removeUserCoordinator($managerUserId) {
    if (!function_exists('db_pdo_remove_user_coordinator')) return false;
    return db_pdo_remove_user_coordinator($managerUserId);
}

function getCoordinatorProjects($userId = null) {
    if ($userId === null) {
        $userId = getEffectiveUserId();
    }
    if (!$userId || !function_exists('db_pdo_get_coordinator_projects')) {
        return array();
    }
    return db_pdo_get_coordinator_projects($userId);
}

function getUserType($user) {
    if (isset($user['user_type']) && $user['user_type']) return $user['user_type'];
    return 'PROGRAMMER';
}

function getUserTypeLabel($type) {
    $labels = array('PROGRAMMER' => 'Programcı', 'ANALYST' => 'Analist', 'OTHER' => 'Diğer');
    return isset($labels[$type]) ? $labels[$type] : $type;
}

function updateUser($id, $data) {
    $update = $data;
    if (isset($data['role'])) {
        $update['role'] = _pdo_global_role($data['role']);
    }

    db_pdo_update_user($id, $update);

    if (isset($data['role'])) {
        $projectId = db_pdo_get_project_id();
        if ($data['role'] === 'SUPER_ADMIN') {
            db_pdo_query(
                "DELETE FROM project_members WHERE project_id = ? AND user_id = ?",
                array($projectId, $id)
            );
        } else {
            $memberRole = _pdo_member_role($data['role']);
            db_pdo_query(
                "UPDATE project_members SET role = ? WHERE project_id = ? AND user_id = ?",
                array($memberRole, $projectId, $id)
            );
            $member = db_pdo_fetch(
                "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                array($projectId, $id)
            );
            if (!$member) {
                db_pdo_query(
                    "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
                    array($projectId, $id, $memberRole)
                );
            }
        }
    }

    return getUserById($id);
}

function deleteUser($id) {
    return db_pdo_delete_user($id);
}

function changePassword($userId, $currentPassword, $newPassword) {
    $user = getUserById($userId);
    if (!$user || !verifyPassword($currentPassword, $user['password_hash'])) {
        return array('error' => 'Mevcut şifre hatalı');
    }
    if (strlen($newPassword) < 6) {
        return array('error' => 'Yeni şifre en az 6 karakter olmalı');
    }
    return updateUser($userId, array('password' => $newPassword));
}

function getAccessibleProjects($userId = null) {
    if ($userId === null) {
        $userId = isset($_SESSION['user_id']) ? $_SESSION['user_id'] : null;
    }
    if (!$userId || !function_exists('db_pdo_get_accessible_projects')) {
        return array();
    }
    // SUPER_ADMIN sees all active projects (not bound by membership)
    if (function_exists('isSuperAdmin') && isSuperAdmin()) {
        return db_pdo_get_all_projects();
    }
    return db_pdo_get_accessible_projects($userId);
}

/* --------------------------- daily notes --------------------------- */

function getDailyNotes($filters = array()) {
    return db_pdo_get_daily_notes($filters);
}

function getDailyNoteById($id) {
    return db_pdo_get_daily_note_by_id($id);
}

function createDailyNote($userId, $date, $content, $tags = '', $jiraLink = '', $files = '[]') {
    return db_pdo_create_daily_note(generateId(), $userId, $date, $content, $tags, $jiraLink, $files);
}

function updateDailyNote($id, $data) {
    return db_pdo_update_daily_note($id, $data);
}

function deleteDailyNote($id) {
    return db_pdo_delete_daily_note($id);
}

/* -------------------------- daily statuses ------------------------- */

function getDailyStatuses($filters = array()) {
    return db_pdo_get_daily_statuses($filters);
}

function getDailyStatusByUserAndDate($userId, $date) {
    return db_pdo_get_daily_status_by_user_and_date($userId, $date);
}

function getNonWorkdayReason($date) {
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', (string)$date)) return '';
    $ts = strtotime($date . ' 12:00:00');
    if ($ts === false) return '';
    $dow = (int)date('N', $ts); // 6=Cmt, 7=Paz
    if ($dow === 6 || $dow === 7) {
        return 'Hafta sonu';
    }
    $holiday = getHoliday($date);
    if (is_array($holiday) && !empty($holiday['date'])) {
        $name = isset($holiday['name']) ? trim($holiday['name']) : '';
        return $name !== '' ? ('Resmi tatil: ' . $name) : 'Resmi tatil';
    }
    return '';
}

function setDailyStatus($userId, $date, $type, $note = '', $options = array()) {
    $validTypes = array('OFFICE', 'REMOTE', 'LEAVE', 'SICK');
    if (!in_array($type, $validTypes, true)) {
        return array('error' => 'Geçersiz durum');
    }

    $secondaryType = (is_array($options) && isset($options['secondary_type'])) ? $options['secondary_type'] : null;
    if ($secondaryType !== null && $secondaryType !== '') {
        if (!in_array($secondaryType, $validTypes, true) || $secondaryType === $type) {
            $secondaryType = null;
        }
    } else {
        $secondaryType = null;
    }

    $leaveType = (is_array($options) && isset($options['leave_type'])) ? trim((string)$options['leave_type']) : null;
    $leaveType = ($leaveType !== '') ? $leaveType : null;
    $hasLeave = ($type === 'LEAVE' || $secondaryType === 'LEAVE');
    if (!$hasLeave) $leaveType = null;

    $allowNonWorkday = is_array($options) && !empty($options['allow_non_workday']);
    if (!$allowNonWorkday) {
        $reason = getNonWorkdayReason($date);
        if ($reason !== '') {
            return array('error' => $reason . ' için durum girişi varsayılan olarak kapalı. Gerekliyse "Hafta sonu/tatil gününe izin ver" seçeneğini işaretleyin.');
        }
    }

    return db_pdo_set_daily_status($userId, $date, $type, $note, $secondaryType, $leaveType);
}

function setDailyStatusRange($userId, $startDate, $endDate, $type, $note = '', $options = array()) {
    $validTypes = array('OFFICE', 'REMOTE', 'LEAVE', 'SICK');
    if (!in_array($type, $validTypes, true)) {
        return array('error' => 'Geçersiz durum');
    }

    $start = new DateTime($startDate);
    $end = new DateTime($endDate);
    if ($start > $end) {
        return array('error' => 'Başlangıç tarihi bitiş tarihinden sonra olamaz');
    }

    $allowNonWorkday = is_array($options) && !empty($options['allow_non_workday']);
    $results = array();
    $skipped = array();
    for ($d = clone $start; $d <= $end; $d->modify('+1 day')) {
        $dateStr = $d->format('Y-m-d');
        if (!$allowNonWorkday) {
            $reason = getNonWorkdayReason($dateStr);
            if ($reason !== '') {
                $skipped[] = $dateStr;
                continue;
            }
        }
        $opt2 = $options;
        $opt2['allow_non_workday'] = true;
        $results[] = setDailyStatus($userId, $dateStr, $type, $note, $opt2);
    }

    if (empty($results) && !empty($skipped)) {
        return array('error' => 'Seçilen aralıktaki tüm günler hafta sonu veya resmi tatil. Gerekliyse "Hafta sonu/tatil gününe izin ver" seçeneğini işaretleyin.');
    }
    if (!empty($skipped)) {
        return array('results' => $results, 'skipped_non_workdays' => $skipped);
    }
    return $results;
}

function deleteDailyStatus($userId, $date) {
    return db_pdo_delete_daily_status($userId, $date);
}

/* ---------------------------- attendances -------------------------- */

function getAttendances($filters = array()) {
    return db_pdo_get_attendances($filters);
}

function getAttendanceByUserAndDate($userId, $date) {
    return db_pdo_get_attendance_by_user_and_date($userId, $date);
}

function setAttendance($userId, $date, $present = true, $note = '') {
    return db_pdo_set_attendance($userId, $date, $present, $note);
}

/* ------------------------------- todos ----------------------------- */

function _pdo_normalize_todo($todo) {
    if (!$todo) return $todo;
    if (isset($todo['status']) && $todo['status'] === 'COMPLETED') $todo['status'] = 'DONE';
    if (!isset($todo['completed_at']) || $todo['completed_at'] === null) $todo['completed_at'] = '';
    if (!isset($todo['due_date']) || $todo['due_date'] === null) $todo['due_date'] = '';
    if (!isset($todo['parent_id']) || $todo['parent_id'] === null) $todo['parent_id'] = '';
    return $todo;
}

function getTodos($filters = array()) {
    if (!empty($filters['status']) && $filters['status'] === 'DONE') {
        $filters['status'] = 'COMPLETED';
    }

    $todos = db_pdo_get_todos($filters);

    $counts = db_pdo_fetchAll(
        "SELECT parent_id, COUNT(*) AS cnt FROM todos WHERE project_id = ? AND parent_id IS NOT NULL GROUP BY parent_id",
        array(db_pdo_get_project_id())
    );
    $children = array();
    foreach ($counts as $row) {
        $children[$row['parent_id']] = (int)$row['cnt'];
    }

    $result = array();
    foreach ($todos as $todo) {
        $todo = _pdo_normalize_todo($todo);
        $todo['subtask_count'] = isset($children[$todo['id']]) ? $children[$todo['id']] : 0;
        $result[] = $todo;
    }
    return $result;
}

function getTodoById($id) {
    return _pdo_normalize_todo(db_pdo_get_todo_by_id($id));
}

function getTodoCounts($userId) {
    $default = array(
        'assigned_open' => 0,
        'assigned_pending' => 0,
        'delegated_pending' => 0,
    );
    if (!function_exists('db_pdo_get_todo_counts')) {
        // JSON backend: getTodos uzerinden say
        $counts = $default;
        foreach (getTodos(array('include_done' => 1)) as $t) {
            $done = in_array($t['status'], array('DONE', 'COMPLETED', 'CANCELLED'), true);
            if ($t['assigned_to'] === $userId && !$done) {
                $counts['assigned_open']++;
                if ($t['status'] === 'TODO') $counts['assigned_pending']++;
            }
            if ($t['creator_id'] === $userId && $t['assigned_to'] !== $userId && $t['status'] === 'TODO') {
                $counts['delegated_pending']++;
            }
        }
        return $counts;
    }
    return db_pdo_get_todo_counts($userId);
}

function createTodo($creatorId, $title, $description = '', $assignedTo = '', $dueDate = '', $priority = 'NORMAL', $parentId = '') {
    $todo = db_pdo_create_todo(generateId(), $creatorId, $title, $description, $assignedTo, $dueDate, $priority, $parentId);
    return _pdo_normalize_todo($todo);
}

function updateTodo($id, $data) {
    if (isset($data['status'])) {
        if (!in_array($data['status'], array('TODO', 'IN_PROGRESS', 'DONE', 'CANCELLED'), true)) {
            unset($data['status']);
        } elseif ($data['status'] === 'DONE') {
            $data['status'] = 'COMPLETED';
        }
    }
    $todo = db_pdo_update_todo($id, $data);
    return _pdo_normalize_todo($todo);
}

function deleteTodo($id) {
    $projectId = db_pdo_get_project_id();
    $children = db_pdo_fetchAll(
        "SELECT id FROM todos WHERE parent_id = ? AND project_id = ?",
        array($id, $projectId)
    );
    foreach ($children as $child) {
        db_pdo_delete_todo($child['id']);
    }
    return db_pdo_delete_todo($id);
}

/* ------------------------------ on-call ---------------------------- */

function getOnCallData() {
    $teamRows = db_pdo_get_on_call_team();
    $team = array();
    foreach ($teamRows as $row) {
        $team[] = $row['id'];
    }

    $rows = db_pdo_get_on_call_assignments_for_range('1970-01-01', '2999-12-31');
    $assignments = array();
    foreach ($rows as $row) {
        $assignments[] = array('date' => $row['date'], 'user_id' => $row['user_id']);
    }

    return array('team' => $team, 'assignments' => $assignments);
}

function saveOnCallData($data) {
    $team = isset($data['team']) ? $data['team'] : array();
    setOnCallTeam($team);

    db_pdo_query("DELETE FROM on_call WHERE project_id = ?", array(db_pdo_get_project_id()));
    if (isset($data['assignments']) && is_array($data['assignments'])) {
        foreach ($data['assignments'] as $a) {
            if (empty($a['date']) || empty($a['user_id'])) continue;
            db_pdo_set_on_call_assignment($a['date'], $a['user_id']);
        }
    }
    return true;
}

function getOnCallTeam() {
    $data = getOnCallData();
    return $data['team'];
}

function setOnCallTeam($teamUserIds) {
    return db_pdo_set_on_call_team($teamUserIds);
}

function getOnCallAssignmentsForMonth($year, $month) {
    $rows = db_pdo_get_on_call_assignments_for_month($year, $month);
    $result = array();
    foreach ($rows as $row) {
        $result[$row['date']] = $row['user_id'];
    }
    return $result;
}

function getOnCallAssignmentsForRange($startDate, $endDate) {
    $rows = db_pdo_get_on_call_assignments_for_range($startDate, $endDate);
    $result = array();
    foreach ($rows as $row) {
        $result[$row['date']] = $row['user_id'];
    }
    return $result;
}

function getOnCallAssignment($date) {
    $row = db_pdo_get_on_call_assignment($date);
    return $row ? $row['user_id'] : null;
}

function setOnCallAssignment($date, $userId) {
    db_pdo_set_on_call_assignment($date, $userId);
    return true;
}

function removeOnCallAssignment($date) {
    return db_pdo_remove_on_call_assignment($date);
}

function getOnCallSuggestions($year, $month) {
    $daysInMonth = (int)date('t', mktime(0, 0, 0, $month, 1, $year));
    $startDate = sprintf('%s-%02d-01', $year, $month);
    $endDate = sprintf('%s-%02d-%02d', $year, $month, $daysInMonth);
    return getOnCallSuggestionsForRange($startDate, $endDate);
}

function getOnCallSuggestionsForRange($startDate, $endDate) {
    $data = getOnCallData();
    $team = $data['team'];
    if (empty($team)) return array();

    $holidays = getHolidays();
    $holidayDates = array();
    foreach ($holidays as $h) {
        $holidayDates[$h['date']] = true;
    }

    $existingAssignments = array();
    foreach ($data['assignments'] as $a) {
        $existingAssignments[$a['date']] = $a['user_id'];
    }

    $suggestions = array();
    $teamIdx = 0;
    $teamCount = count($team);

    $lastDateBefore = '';
    foreach ($data['assignments'] as $a) {
        if ($a['date'] < $startDate && $a['date'] > $lastDateBefore) {
            $lastDateBefore = $a['date'];
        }
    }
    if ($lastDateBefore && isset($existingAssignments[$lastDateBefore])) {
        $lastUserId = $existingAssignments[$lastDateBefore];
        foreach ($team as $idx => $uid) {
            if ($uid === $lastUserId) {
                $teamIdx = ($idx + 1) % $teamCount;
                break;
            }
        }
    }

    $start = new DateTime($startDate);
    $end = new DateTime($endDate);
    for ($d = clone $start; $d <= $end; $d->modify('+1 day')) {
        $dateStr = $d->format('Y-m-d');
        $dow = (int)$d->format('w');
        if ($dow === 0 || $dow === 6) continue;
        if (isset($holidayDates[$dateStr])) continue;
        if (isset($existingAssignments[$dateStr])) continue;

        $suggestions[$dateStr] = $team[$teamIdx];
        $teamIdx = ($teamIdx + 1) % $teamCount;
    }

    return $suggestions;
}

/* ------------------------------ holidays --------------------------- */

function getHolidays() {
    return db_pdo_get_holidays();
}

function getHoliday($date) {
    return db_pdo_get_holiday($date);
}

function saveHoliday($date, $name, $isHalfDay = false) {
    return db_pdo_save_holiday($date, $name, false, $isHalfDay);
}

function deleteHoliday($date) {
    return db_pdo_delete_holiday($date);
}

function updateHoliday($originalDate, $newDate, $name, $isHalfDay = false) {
    return db_pdo_update_holiday($originalDate, $newDate, $name, $isHalfDay);
}

/* ---------------------- missing daily calculation ------------------ */

function _isFullDayHoliday($holiday) {
    if (!is_array($holiday) || empty($holiday['date'])) return false;
    $half = isset($holiday['is_half_day']) ? $holiday['is_half_day'] : false;
    return !(($half === true) || ($half === 1) || ($half === '1') || ($half === 't') || ($half === 'true'));
}

/**
 * Days where a daily note is expected: weekdays, excluding full-day holidays.
 * Half-day holidays are kept (a daily note is still required).
 *
 * @return array Y-m-d strings
 */
function getRequiredDailyDates($startDate, $endDate) {
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $startDate)
        || !preg_match('/^\d{4}-\d{2}-\d{2}$/', $endDate)
        || $startDate > $endDate) {
        return array();
    }

    $fullHolidays = array();
    foreach (getHolidays() as $holiday) {
        if (_isFullDayHoliday($holiday)) {
            $fullHolidays[substr($holiday['date'], 0, 10)] = true;
        }
    }

    $dates = array();
    $cursor = new DateTime($startDate);
    $end = new DateTime($endDate);
    while ($cursor <= $end) {
        $date = $cursor->format('Y-m-d');
        $dow = (int)$cursor->format('N'); // 1=Mon .. 7=Sun
        if ($dow < 6 && !isset($fullHolidays[$date])) {
            $dates[] = $date;
        }
        $cursor->modify('+1 day');
    }
    return $dates;
}

/**
 * Required days without a note, excluding LEAVE/SICK days.
 *
 * @return array Y-m-d strings
 */
function getMissingDailyDates($userId, $startDate, $endDate) {
    $required = getRequiredDailyDates($startDate, $endDate);
    if (!$userId || empty($required)) return array();

    $filters = array('user_id' => $userId, 'start_date' => $startDate, 'end_date' => $endDate);
    $noteDates = array();
    foreach (getDailyNotes($filters) as $note) {
        $noteDates[substr($note['date'], 0, 10)] = true;
    }

    $exemptDates = array();
    foreach (getDailyStatuses($filters) as $status) {
        if (isset($status['type']) && ($status['type'] === STATUS_LEAVE || $status['type'] === STATUS_SICK)) {
            $exemptDates[substr($status['date'], 0, 10)] = true;
        }
    }

    $missing = array();
    foreach ($required as $date) {
        if (!isset($noteDates[$date]) && !isset($exemptDates[$date])) {
            $missing[] = $date;
        }
    }
    return $missing;
}

/* ----------------------------- jira tasks -------------------------- */

function _pdo_normalize_jira_task($task) {
    if (!$task) return $task;
    if (isset($task['status'])) {
        if ($task['status'] === 'IN_PROGRESS') $task['status'] = 'ASSIGNED';
        if ($task['status'] === 'COMPLETED') $task['status'] = 'DONE';
    }
    if (!isset($task['assigned_to']) || $task['assigned_to'] === null) $task['assigned_to'] = '';
    if (!isset($task['assigned_at']) || $task['assigned_at'] === null) $task['assigned_at'] = '';
    return $task;
}

function getJiraTasks($filters = array()) {
    if (!empty($filters['status'])) {
        if ($filters['status'] === 'ASSIGNED') $filters['status'] = 'IN_PROGRESS';
        if ($filters['status'] === 'DONE') $filters['status'] = 'COMPLETED';
    }
    $tasks = db_pdo_get_jira_tasks($filters);
    foreach ($tasks as &$task) {
        $task = _pdo_normalize_jira_task($task);
    }
    return $tasks;
}

function getJiraTaskById($id) {
    return _pdo_normalize_jira_task(db_pdo_get_jira_task_by_id($id));
}

function saveJiraTask($data) {
    if (empty($data['created_by']) && isset($_SESSION['user_id'])) {
        $data['created_by'] = $_SESSION['user_id'];
    }
    return _pdo_normalize_jira_task(db_pdo_save_jira_task($data));
}

function deleteJiraTask($id) {
    return db_pdo_delete_jira_task($id);
}

/* ------------------------ evaluation periods ----------------------- */

function getEvaluationPeriods() {
    return db_pdo_get_evaluation_periods();
}

function getEvaluationPeriodById($id) {
    return db_pdo_get_evaluation_period_by_id($id);
}

function createEvaluationPeriod($name, $start_date, $end_date) {
    return db_pdo_create_evaluation_period(generateId(), $name, $start_date, $end_date);
}

function updateEvaluationPeriod($id, $data) {
    return db_pdo_update_evaluation_period($id, $data);
}

function deleteEvaluationPeriod($id) {
    return db_pdo_delete_evaluation_period($id);
}

/* ------------------------ evaluation criteria ---------------------- */

function getEvaluationCriteria() {
    return db_pdo_get_evaluation_criteria();
}

function getEvaluationCriteriaById($id) {
    return db_pdo_get_evaluation_criterion_by_id($id);
}

function createEvaluationCriteria($name, $description = '', $weight = 0) {
    return db_pdo_create_evaluation_criterion(generateId(), $name, $description, $weight);
}

function updateEvaluationCriteria($id, $data) {
    return db_pdo_update_evaluation_criterion($id, $data);
}

function deleteEvaluationCriteria($id) {
    return db_pdo_delete_evaluation_criterion($id);
}

/* ---------------------------- evaluations -------------------------- */

function _pdo_normalize_evaluation($e) {
    if (!$e) return $e;
    if (isset($e['scores']) && is_string($e['scores'])) {
        $decoded = json_decode($e['scores'], true);
        $e['scores'] = is_array($decoded) ? $decoded : array();
    }
    return $e;
}

function getEvaluations($filters = array()) {
    $evaluations = db_pdo_get_evaluations($filters);
    foreach ($evaluations as &$e) {
        $e = _pdo_normalize_evaluation($e);
    }
    return $evaluations;
}

function getEvaluationById($id) {
    return _pdo_normalize_evaluation(db_pdo_get_evaluation_by_id($id));
}

function createEvaluation($userId, $periodId, $scores, $notes = '') {
    $evaluation = db_pdo_create_evaluation(generateId(), $userId, $periodId, $scores, $notes);
    return _pdo_normalize_evaluation($evaluation);
}

function updateEvaluation($id, $data) {
    $evaluation = db_pdo_update_evaluation($id, $data);
    return _pdo_normalize_evaluation($evaluation);
}

function deleteEvaluation($id) {
    return db_pdo_delete_evaluation($id);
}

function calculateWeightedEvaluation($scores, $criteria) {
    return db_pdo_calculate_weighted_evaluation($scores, $criteria);
}

/* ------------------------------ reports ---------------------------- */

function getUsersWithMissingStatus() {
    return db_pdo_get_users_with_missing_status();
}

function getPerformanceReport($periodId) {
    return db_pdo_get_performance_report($periodId);
}

/* ------------------------- Destek & Talep ------------------------- */

function getSupportRequests($filters = array()) {
    return db_pdo_get_support_requests($filters);
}

function getSupportRequestById($id) {
    return db_pdo_get_support_request_by_id($id);
}

function getSupportRequestCounts() {
    return db_pdo_get_support_request_counts();
}

function getSupportRequestModules() {
    return db_pdo_get_support_request_modules();
}

function createSupportRequest($id, $data) {
    return db_pdo_create_support_request($id, $data);
}

function updateSupportRequest($id, $data) {
    return db_pdo_update_support_request($id, $data);
}

function deleteSupportRequest($id) {
    return db_pdo_delete_support_request($id);
}

function addSupportRequestComment($requestId, $userId, $comment, $commentType = 'COMMENT') {
    return db_pdo_add_support_request_comment(generateId(), $requestId, $userId, $comment, $commentType);
}

function getSupportRequestComments($requestId) {
    return db_pdo_get_support_request_comments($requestId);
}

function getSupportRequestAttachments($requestId) {
    return db_pdo_get_support_request_attachments($requestId);
}

function getSupportAttachmentById($id) {
    return db_pdo_get_support_attachment_by_id($id);
}

function createSupportAttachment($id, $requestId, $fileName, $filePath, $mimeType, $fileSize, $uploadedBy) {
    return db_pdo_create_support_attachment($id, $requestId, $fileName, $filePath, $mimeType, $fileSize, $uploadedBy);
}

function deleteSupportAttachment($id) {
    return db_pdo_delete_support_attachment($id);
}
