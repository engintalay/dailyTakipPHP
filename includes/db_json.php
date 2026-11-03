<?php
/**
 * JSON File-based Database for PHP 5.3+ (no SQLite required)
 * Simple flat-file storage compatible with the existing API
 */

define('DB_DIR', __DIR__ . '/../data/');
define('DB_USERS', DB_DIR . 'users.json');
define('DB_NOTES', DB_DIR . 'daily_notes.json');
define('DB_STATUSES', DB_DIR . 'daily_statuses.json');
define('DB_ATTENDANCES', DB_DIR . 'attendances.json');
define('DB_TODOS', DB_DIR . 'todos.json');
define('DB_ONCALL', DB_DIR . 'on_call.json');
define('DB_HOLIDAYS', DB_DIR . 'holidays.json');
define('DB_JIRA_TASKS', DB_DIR . 'jira_tasks.json');
define('DB_EVALUATION_PERIODS', DB_DIR . 'evaluation_periods.json');
define('DB_EVALUATION_CRITERIA', DB_DIR . 'evaluation_criteria.json');
define('DB_EVALUATIONS', DB_DIR . 'evaluations.json');

if (!is_dir(DB_DIR)) {
    mkdir(DB_DIR, 0755, true);
}

function _unicodeJsonReplace($m) {
    return html_entity_decode("&#" . hexdec($m[1]) . ";", ENT_COMPAT, "UTF-8");
}

function unicodeJsonEncode($data, $pretty = false) {
    $json = json_encode($data);
    if (!$json) return '[]';
    $json = preg_replace_callback('/\\\\u([0-9a-f]{4})/i', '_unicodeJsonReplace', $json);
    if ($pretty) {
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
    return $json;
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

function db() {
    return null; // Not using PDO anymore
}

function initDatabase() {
    // Ensure files exist
    if (!file_exists(DB_USERS)) saveJson(DB_USERS, array());
    if (!file_exists(DB_NOTES)) saveJson(DB_NOTES, array());
    if (!file_exists(DB_STATUSES)) saveJson(DB_STATUSES, array());
    if (!file_exists(DB_ATTENDANCES)) saveJson(DB_ATTENDANCES, array());
    if (!file_exists(DB_TODOS)) saveJson(DB_TODOS, array());
    if (!file_exists(DB_ONCALL)) saveJson(DB_ONCALL, array('team' => array(), 'assignments' => array()));
    if (!file_exists(DB_HOLIDAYS)) saveJson(DB_HOLIDAYS, array());
    if (!file_exists(DB_JIRA_TASKS)) saveJson(DB_JIRA_TASKS, array());
    // Evaluation files
    if (!file_exists(DB_EVALUATION_PERIODS)) saveJson(DB_EVALUATION_PERIODS, array());
    if (!file_exists(DB_EVALUATION_CRITERIA)) saveJson(DB_EVALUATION_CRITERIA, array());
    if (!file_exists(DB_EVALUATIONS)) saveJson(DB_EVALUATIONS, array());
    // Ensure all data files are writable (fix permission issues with ssh mount)
    $files = glob(DB_DIR . '*.json');
    if (is_array($files)) {
        foreach ($files as $f) {
            @chmod($f, 0666);
        }
    }
}

function seedDefaultUsers() {
    $users = array(
        array(
            'id' => generateId(),
            'name' => 'Admin',
            'email' => 'admin@dailytakip.com',
            'password_hash' => passwordHash('admin123'),
            'role' => 'ADMIN',
            'is_active' => 1,
            'created_at' => date('Y-m-d H:i:s')
        ),
        array(
            'id' => generateId(),
            'name' => 'Ali Yılmaz',
            'email' => 'ali@dailytakip.com',
            'password_hash' => passwordHash('user123'),
            'role' => 'MEMBER',
            'is_active' => 1,
            'created_at' => date('Y-m-d H:i:s')
        ),
        array(
            'id' => generateId(),
            'name' => 'Ayşe Demir',
            'email' => 'ayse@dailytakip.com',
            'password_hash' => passwordHash('user123'),
            'role' => 'MEMBER',
            'is_active' => 1,
            'created_at' => date('Y-m-d H:i:s')
        )
    );
    saveJson(DB_USERS, $users);
}

// Evaluation functions
function getEvaluationPeriods() {
    $periods = loadJson(DB_EVALUATION_PERIODS);
    usort($periods, function($a, $b) { return strcmp($b['start_date'], $a['start_date']); });
    return $periods;
}

function getEvaluationPeriodById($id) {
    $periods = loadJson(DB_EVALUATION_PERIODS);
    foreach ($periods as $p) {
        if ($p['id'] === $id) return $p;
    }
    return null;
}

function createEvaluationPeriod($name, $start_date, $end_date) {
    $periods = loadJson(DB_EVALUATION_PERIODS);
    $period = array(
        'id' => generateId(),
        'name' => $name,
        'start_date' => $start_date,
        'end_date' => $end_date,
        'created_at' => date('Y-m-d H:i:s')
    );
    $periods[] = $period;
    saveJson(DB_EVALUATION_PERIODS, $periods);
    return $period;
}

function updateEvaluationPeriod($id, $data) {
    $periods = loadJson(DB_EVALUATION_PERIODS);
    foreach ($periods as &$p) {
        if ($p['id'] === $id) {
            if (isset($data['name'])) $p['name'] = $data['name'];
            if (isset($data['start_date'])) $p['start_date'] = $data['start_date'];
            if (isset($data['end_date'])) $p['end_date'] = $data['end_date'];
            break;
        }
    }
    saveJson(DB_EVALUATION_PERIODS, $periods);
    return getEvaluationPeriodById($id);
}

function deleteEvaluationPeriod($id) {
    $periods = loadJson(DB_EVALUATION_PERIODS);
    $periods = array_filter($periods, function($p) use ($id) { return $p['id'] !== $id; });
    saveJson(DB_EVALUATION_PERIODS, array_values($periods));
    return true;
}

function getEvaluationCriteria() {
    $criteria = loadJson(DB_EVALUATION_CRITERIA);
    return $criteria;
}

function getEvaluationCriteriaById($id) {
    $criteria = loadJson(DB_EVALUATION_CRITERIA);
    foreach ($criteria as $c) {
        if ($c['id'] === $id) return $c;
    }
    return null;
}

function createEvaluationCriteria($name, $description = '') {
    $criteria = loadJson(DB_EVALUATION_CRITERIA);
    $criterion = array(
        'id' => generateId(),
        'name' => $name,
        'description' => $description,
        'created_at' => date('Y-m-d H:i:s')
    );
    $criteria[] = $criterion;
    saveJson(DB_EVALUATION_CRITERIA, $criteria);
    return $criterion;
}

function updateEvaluationCriteria($id, $data) {
    $criteria = loadJson(DB_EVALUATION_CRITERIA);
    foreach ($criteria as &$c) {
        if ($c['id'] === $id) {
            if (isset($data['name'])) $c['name'] = $data['name'];
            if (isset($data['description'])) $c['description'] = $data['description'];
            break;
        }
    }
    saveJson(DB_EVALUATION_CRITERIA, $criteria);
    return getEvaluationCriteriaById($id);
}

function deleteEvaluationCriteria($id) {
    $criteria = loadJson(DB_EVALUATION_CRITERIA);
    $criteria = array_filter($criteria, function($c) use ($id) { return $c['id'] !== $id; });
    saveJson(DB_EVALUATION_CRITERIA, array_values($criteria));
    return true;
}

function getEvaluations($filters = array()) {
    $evaluations = loadJson(DB_EVALUATIONS);
    $users = loadJson(DB_USERS);
    $periods = loadJson(DB_EVALUATION_PERIODS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u['name'];
    $periodMap = array();
    foreach ($periods as $p) $periodMap[$p['id']] = $p;

    $result = array();
    foreach ($evaluations as $e) {
        if (!empty($filters['user_id']) && $e['user_id'] !== $filters['user_id']) continue;
        if (!empty($filters['period_id']) && $e['period_id'] !== $filters['period_id']) continue;
        if (!empty($filters['start_date']) && $e['evaluated_at'] < $filters['start_date']) continue;
        if (!empty($filters['end_date']) && $e['evaluated_at'] > $filters['end_date'] . ' 23:59:59') continue;

        $e['user_name'] = isset($userMap[$e['user_id']]) ? $userMap[$e['user_id']] : 'Bilinmeyen';
        $e['period_name'] = isset($periodMap[$e['period_id']]) ? $periodMap[$e['period_id']]['name'] : 'Bilinmeyen';
        $result[] = $e;
    }

    usort($result, function($a, $b) { return strcmp($b['evaluated_at'], $a['evaluated_at']); });
    return $result;
}

function getEvaluationById($id) {
    $evaluations = loadJson(DB_EVALUATIONS);
    foreach ($evaluations as $e) {
        if ($e['id'] === $id) return $e;
    }
    return null;
}

function createEvaluation($userId, $periodId, $scores, $notes = '') {
    $evaluations = loadJson(DB_EVALUATIONS);
    $evaluation = array(
        'id' => generateId(),
        'user_id' => $userId,
        'period_id' => $periodId,
        'scores' => $scores,
        'notes' => $notes,
        'evaluated_at' => date('Y-m-d H:i:s'),
        'created_at' => date('Y-m-d H:i:s')
    );
    $evaluations[] = $evaluation;
    saveJson(DB_EVALUATIONS, $evaluations);
    return $evaluation;
}

function updateEvaluation($id, $data) {
    $evaluations = loadJson(DB_EVALUATIONS);
    foreach ($evaluations as &$e) {
        if ($e['id'] === $id) {
            if (isset($data['scores'])) $e['scores'] = $data['scores'];
            if (isset($data['notes'])) $e['notes'] = $data['notes'];
            break;
        }
    }
    saveJson(DB_EVALUATIONS, $evaluations);
    return getEvaluationById($id);
}

function deleteEvaluation($id) {
    $evaluations = loadJson(DB_EVALUATIONS);
    $evaluations = array_filter($evaluations, function($e) use ($id) { return $e['id'] !== $id; });
    saveJson(DB_EVALUATIONS, array_values($evaluations));
    return true;
}

/**
 * Ağırlıklı performans puanı hesapla
 * @param array $scores Puanlar [criterion_id => score] (0-10 arası)
 * @param array $criteria Kriterler (weight bilgisi içeren)
 * @return array ['weighted_avg' => float, 'raw_avg' => float, 'rating' => string]
 */
function calculateWeightedEvaluation($scores, $criteria) {
    if (empty($scores) || empty($criteria)) {
        return array('weighted_avg' => null, 'raw_avg' => null, 'rating' => '-');
    }
    
    // Kriterleri id'ye göre eşleştir
    $criteriaMap = array();
    foreach ($criteria as $c) {
        $criteriaMap[$c['id']] = $c;
    }
    
    $totalWeightedScore = 0;
    $totalWeight = 0;
    $rawSum = 0;
    $count = 0;
    
    foreach ($scores as $criterionId => $score) {
        // Puanı 0-10 arası kısın
        $s = (int)$score;
        if ($s < 0) $s = 0;
        if ($s > 10) $s = 10;
        
        $rawSum += $s;
        $count++;
        
        // Ağırlık kontrolü (eski veri için default 0)
        $weight = isset($criteriaMap[$criterionId]['weight']) ? (int)$criteriaMap[$criterionId]['weight'] : 0;
        
        // Ağırlıklı puan toplamı
        $totalWeightedScore += $s * $weight;
        $totalWeight += $weight;
    }
    
    // Ağırlıklı ortalama
    $weightedAvg = $totalWeight > 0 ? round($totalWeightedScore / $totalWeight, 2) : null;
    
    // Basit ortalama (ağırlıksız)
    $rawAvg = $count > 0 ? round($rawSum / $count, 2) : null;
    
    // Rating belirleme (0-10 ölçeğine göre)
    $rating = '';
    if ($weightedAvg !== null) {
        if ($weightedAvg <= 2) $rating = 'Çok yetersiz';
        elseif ($weightedAvg <= 4) $rating = 'Gelişime açık';
        elseif ($weightedAvg <= 6) $rating = 'Beklentileri karşılıyor';
        elseif ($weightedAvg <= 8) $rating = 'Beklentilerin üzerinde';
        else $rating = 'Üstün performans';
    }
    
    return array(
        'weighted_avg' => $weightedAvg,
        'raw_avg' => $rawAvg,
        'rating' => $rating
    );
}

function generateId() {
    return sprintf('%04x%04x-%04x-%04x-%04x-%04x%04x%04x',
        mt_rand(0, 0xffff), mt_rand(0, 0xffff),
        mt_rand(0, 0xffff),
        mt_rand(0, 0x0fff) | 0x4000,
        mt_rand(0, 0x3fff) | 0x8000,
        mt_rand(0, 0xffff), mt_rand(0, 0xffff), mt_rand(0, 0xffff)
    );
}

function passwordHash($password) {
    if (function_exists('password_hash')) {
        return password_hash($password, PASSWORD_BCRYPT, array('cost' => 12));
    }
    $salt = '$2y$12$' . substr(str_replace('+', '.', base64_encode(openssl_random_pseudo_bytes(16))), 0, 22);
    return crypt($password, $salt);
}

function verifyPassword($password, $hash) {
    if (function_exists('password_verify')) {
        return password_verify($password, $hash);
    }
    return crypt($password, $hash) === $hash;
}

// User functions
function getUserById($id) {
    $users = loadJson(DB_USERS);
    foreach ($users as $u) {
        if ($u['id'] === $id) return $u;
    }
    return null;
}

function getUserByEmail($email) {
    $users = loadJson(DB_USERS);
    foreach ($users as $u) {
        if ($u['email'] === $email) return $u;
    }
    return null;
}

function getAllUsers($activeOnly = true) {
    $users = loadJson(DB_USERS);
    if ($activeOnly) {
        $users = array_filter($users, function($u) { return $u['is_active']; });
    }
    usort($users, function($a, $b) { return strcmp($a['name'], $b['name']); });
    return array_values($users);
}

function createUser($name, $email, $password, $role = 'MEMBER') {
    if (getUserByEmail($email)) {
        return array('error' => 'Bu e-posta zaten kayıtlı');
    }
    $users = loadJson(DB_USERS);
    $user = array(
        'id' => generateId(),
        'name' => $name,
        'email' => $email,
        'password_hash' => passwordHash($password),
        'role' => $role,
        'is_active' => 1,
        'created_at' => date('Y-m-d H:i:s')
    );
    $users[] = $user;
    saveJson(DB_USERS, $users);
    return $user;
}

function updateUser($id, $data) {
    $users = loadJson(DB_USERS);
    foreach ($users as &$u) {
        if ($u['id'] === $id) {
            if (isset($data['name'])) $u['name'] = $data['name'];
            if (isset($data['email'])) $u['email'] = $data['email'];
            if (isset($data['role'])) $u['role'] = $data['role'];
            if (isset($data['is_active'])) $u['is_active'] = $data['is_active'] ? 1 : 0;
            if (isset($data['password']) && !empty($data['password'])) {
                $u['password_hash'] = passwordHash($data['password']);
            }
            break;
        }
    }
    saveJson(DB_USERS, $users);
    return getUserById($id);
}

function deleteUser($id) {
    $users = loadJson(DB_USERS);
    $users = array_filter($users, function($u) use ($id) { return $u['id'] !== $id; });
    saveJson(DB_USERS, array_values($users));
    return true;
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

// Daily Notes functions
function getDailyNotes($filters = array()) {
    $notes = loadJson(DB_NOTES);
    $users = loadJson(DB_USERS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u;

    $result = array();
    foreach ($notes as $n) {
        if (!empty($filters['user_id']) && $n['user_id'] !== $filters['user_id']) continue;
        if (!empty($filters['search']) && stripos($n['content'], $filters['search']) === false) continue;
        if (!empty($filters['tag']) && stripos($n['tags'], $filters['tag']) === false) continue;
        if (!empty($filters['start_date']) && $n['date'] < $filters['start_date']) continue;
        if (!empty($filters['end_date']) && $n['date'] > $filters['end_date'] . ' 23:59:59') continue;

        $n['name'] = isset($userMap[$n['user_id']]) ? $userMap[$n['user_id']]['name'] : 'Bilinmeyen';
        $n['email'] = isset($userMap[$n['user_id']]) ? $userMap[$n['user_id']]['email'] : '';
        $result[] = $n;
    }

    usort($result, function($a, $b) {
        $dateCompare = strcmp($b['date'], $a['date']);
        if ($dateCompare !== 0) return $dateCompare;
        $aCreated = isset($a['created_at']) ? $a['created_at'] : '';
        $bCreated = isset($b['created_at']) ? $b['created_at'] : '';
        return strcmp($bCreated, $aCreated);
    });

    if (!empty($filters['limit'])) $result = array_slice($result, 0, (int)$filters['limit']);
    if (!empty($filters['offset'])) $result = array_slice($result, (int)$filters['offset']);

    return $result;
}

function getDailyNoteById($id) {
    $notes = loadJson(DB_NOTES);
    foreach ($notes as $n) {
        if ($n['id'] === $id) return $n;
    }
    return null;
}

function createDailyNote($userId, $date, $content, $tags = '', $jiraLink = '', $files = '[]') {
    $notes = loadJson(DB_NOTES);
    $note = array(
        'id' => generateId(),
        'user_id' => $userId,
        'date' => $date,
        'content' => $content,
        'tags' => $tags,
        'jira_link' => $jiraLink,
        'files' => $files,
        'created_at' => date('Y-m-d H:i:s')
    );
    $notes[] = $note;
    saveJson(DB_NOTES, $notes);
    return $note;
}

function updateDailyNote($id, $data) {
    $notes = loadJson(DB_NOTES);
    foreach ($notes as &$n) {
        if ($n['id'] === $id) {
            if (isset($data['date'])) $n['date'] = $data['date'];
            if (isset($data['content'])) $n['content'] = $data['content'];
            if (isset($data['tags'])) $n['tags'] = $data['tags'];
            if (isset($data['jira_link'])) $n['jira_link'] = $data['jira_link'];
            if (isset($data['files'])) $n['files'] = $data['files'];
            break;
        }
    }
    saveJson(DB_NOTES, $notes);
    return getDailyNoteById($id);
}

function deleteDailyNote($id) {
    $notes = loadJson(DB_NOTES);
    $notes = array_filter($notes, function($n) use ($id) { return $n['id'] !== $id; });
    saveJson(DB_NOTES, array_values($notes));
    return true;
}

// Daily Status functions
function getDailyStatuses($filters = array()) {
    $statuses = loadJson(DB_STATUSES);
    $users = loadJson(DB_USERS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u;

    $result = array();
    foreach ($statuses as $s) {
        if (!empty($filters['user_id']) && $s['user_id'] !== $filters['user_id']) continue;
        if (!empty($filters['date'])) {
            $d = $filters['date'];
            $next = date('Y-m-d', strtotime($d . ' +1 day'));
            if ($s['date'] < $d || $s['date'] >= $next) continue;
        }
        if (!empty($filters['start_date']) && $s['date'] < $filters['start_date']) continue;
        if (!empty($filters['end_date']) && $s['date'] > $filters['end_date'] . ' 23:59:59') continue;

        $s['name'] = isset($userMap[$s['user_id']]) ? $userMap[$s['user_id']]['name'] : 'Bilinmeyen';
        $s['email'] = isset($userMap[$s['user_id']]) ? $userMap[$s['user_id']]['email'] : '';
        $result[] = $s;
    }

    usort($result, function($a, $b) { return strcmp($b['date'], $a['date']); });

    if (!empty($filters['limit'])) $result = array_slice($result, 0, (int)$filters['limit']);

    return $result;
}

function getDailyStatusByUserAndDate($userId, $date) {
    $statuses = loadJson(DB_STATUSES);
    foreach ($statuses as $s) {
        if ($s['user_id'] === $userId && strpos($s['date'], $date) === 0) {
            return $s;
        }
    }
    return null;
}

function setDailyStatus($userId, $date, $type, $note = '') {
    $validTypes = array('OFFICE', 'REMOTE', 'LEAVE', 'SICK');
    if (!in_array($type, $validTypes)) {
        return array('error' => 'Geçersiz durum');
    }

    $statuses = loadJson(DB_STATUSES);
    $found = false;
    foreach ($statuses as &$s) {
        if ($s['user_id'] === $userId && strpos($s['date'], $date) === 0) {
            $s['type'] = $type;
            $s['note'] = $note;
            $found = true;
            break;
        }
    }
    if (!$found) {
        $statuses[] = array(
            'id' => generateId(),
            'user_id' => $userId,
            'date' => $date,
            'type' => $type,
            'note' => $note,
            'created_at' => date('Y-m-d H:i:s')
        );
    }
    saveJson(DB_STATUSES, $statuses);
    return getDailyStatusByUserAndDate($userId, $date);
}

function setDailyStatusRange($userId, $startDate, $endDate, $type, $note = '') {
    $validTypes = array('OFFICE', 'REMOTE', 'LEAVE', 'SICK');
    if (!in_array($type, $validTypes)) {
        return array('error' => 'Geçersiz durum');
    }

    $start = new DateTime($startDate);
    $end = new DateTime($endDate);
    $results = array();

    for ($d = clone $start; $d <= $end; $d->modify('+1 day')) {
        $dateStr = $d->format('Y-m-d');
        $results[] = setDailyStatus($userId, $dateStr, $type, $note);
    }
    return $results;
}

function deleteDailyStatus($userId, $date) {
    $statuses = loadJson(DB_STATUSES);
    $statuses = array_filter($statuses, function($s) use ($userId, $date) {
        return !($s['user_id'] === $userId && strpos($s['date'], $date) === 0);
    });
    saveJson(DB_STATUSES, array_values($statuses));
    return true;
}

// Attendance functions
function getAttendances($filters = array()) {
    $attendances = loadJson(DB_ATTENDANCES);
    $users = loadJson(DB_USERS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u;

    $result = array();
    foreach ($attendances as $a) {
        if (!empty($filters['user_id']) && $a['user_id'] !== $filters['user_id']) continue;
        if (!empty($filters['start_date']) && $a['date'] < $filters['start_date']) continue;
        if (!empty($filters['end_date']) && $a['date'] > $filters['end_date'] . ' 23:59:59') continue;

        $a['name'] = isset($userMap[$a['user_id']]) ? $userMap[$a['user_id']]['name'] : 'Bilinmeyen';
        $a['email'] = isset($userMap[$a['user_id']]) ? $userMap[$a['user_id']]['email'] : '';
        $result[] = $a;
    }

    usort($result, function($a, $b) {
        $cmp = strcmp($b['date'], $a['date']);
        if ($cmp === 0) return strcmp($a['user_id'], $b['user_id']);
        return $cmp;
    });

    return $result;
}

function getAttendanceByUserAndDate($userId, $date) {
    $attendances = loadJson(DB_ATTENDANCES);
    foreach ($attendances as $a) {
        if ($a['user_id'] === $userId && strpos($a['date'], $date) === 0) {
            return $a;
        }
    }
    return null;
}

function setAttendance($userId, $date, $present = true, $note = '') {
    $attendances = loadJson(DB_ATTENDANCES);
    $found = false;
    foreach ($attendances as &$a) {
        if ($a['user_id'] === $userId && strpos($a['date'], $date) === 0) {
            $a['present'] = $present ? 1 : 0;
            $a['note'] = $note;
            $found = true;
            break;
        }
    }
    if (!$found) {
        $attendances[] = array(
            'id' => generateId(),
            'user_id' => $userId,
            'date' => $date,
            'present' => $present ? 1 : 0,
            'note' => $note,
            'created_at' => date('Y-m-d H:i:s')
        );
    }
    saveJson(DB_ATTENDANCES, $attendances);
    return getAttendanceByUserAndDate($userId, $date);
}

// Todo functions
function getTodos($filters = array()) {
    $todos = loadJson(DB_TODOS);
    $users = loadJson(DB_USERS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u['name'];

    $children = array();
    foreach ($todos as $todo) {
        if (!empty($todo['parent_id'])) {
            if (!isset($children[$todo['parent_id']])) $children[$todo['parent_id']] = 0;
            $children[$todo['parent_id']]++;
        }
    }

    $result = array();
    foreach ($todos as $todo) {
        if (!empty($filters['assigned_to']) && $todo['assigned_to'] !== $filters['assigned_to']) continue;
        if (!empty($filters['creator_id']) && $todo['creator_id'] !== $filters['creator_id']) continue;
        if (!empty($filters['parent_id']) && $todo['parent_id'] !== $filters['parent_id']) continue;
        if (!empty($filters['status']) && $todo['status'] !== $filters['status']) continue;
        if (empty($filters['include_done']) && $todo['status'] === 'DONE') continue;

        $todo['creator_name'] = isset($userMap[$todo['creator_id']]) ? $userMap[$todo['creator_id']] : 'Bilinmeyen';
        $todo['assignee_name'] = isset($userMap[$todo['assigned_to']]) ? $userMap[$todo['assigned_to']] : 'Atanmamış';
        $todo['subtask_count'] = isset($children[$todo['id']]) ? $children[$todo['id']] : 0;
        $result[] = $todo;
    }

    usort($result, function($a, $b) {
        if ($a['status'] === 'DONE' && $b['status'] !== 'DONE') return 1;
        if ($a['status'] !== 'DONE' && $b['status'] === 'DONE') return -1;
        return strcmp($b['created_at'], $a['created_at']);
    });
    return $result;
}

function getTodoById($id) {
    $todos = loadJson(DB_TODOS);
    foreach ($todos as $todo) {
        if ($todo['id'] === $id) return $todo;
    }
    return null;
}

function createTodo($creatorId, $title, $description = '', $assignedTo = '', $dueDate = '', $priority = 'NORMAL', $parentId = '') {
    $todos = loadJson(DB_TODOS);
    $todo = array(
        'id' => generateId(),
        'parent_id' => $parentId,
        'title' => $title,
        'description' => $description,
        'creator_id' => $creatorId,
        'assigned_to' => $assignedTo ? $assignedTo : $creatorId,
        'status' => 'TODO',
        'priority' => in_array($priority, array('LOW', 'NORMAL', 'HIGH')) ? $priority : 'NORMAL',
        'due_date' => $dueDate,
        'created_at' => date('Y-m-d H:i:s'),
        'updated_at' => date('Y-m-d H:i:s'),
        'completed_at' => ''
    );
    $todos[] = $todo;
    saveJson(DB_TODOS, $todos);
    return $todo;
}

function updateTodo($id, $data) {
    $todos = loadJson(DB_TODOS);
    $updated = null;
    foreach ($todos as &$todo) {
        if ($todo['id'] !== $id) continue;
        foreach (array('title', 'description', 'assigned_to', 'due_date', 'priority', 'parent_id') as $field) {
            if (isset($data[$field])) $todo[$field] = $data[$field];
        }
        if (isset($data['status']) && in_array($data['status'], array('TODO', 'IN_PROGRESS', 'DONE'))) {
            $todo['status'] = $data['status'];
            $todo['completed_at'] = $data['status'] === 'DONE' ? date('Y-m-d H:i:s') : '';
        }
        $todo['updated_at'] = date('Y-m-d H:i:s');
        $updated = $todo;
        break;
    }
    saveJson(DB_TODOS, $todos);
    return $updated;
}

function deleteTodo($id) {
    $todos = loadJson(DB_TODOS);
    $kept = array();
    foreach ($todos as $todo) {
        if ($todo['id'] !== $id && $todo['parent_id'] !== $id) $kept[] = $todo;
    }
    saveJson(DB_TODOS, $kept);
    return true;
}

// On-Call functions
function getOnCallData() {
    $data = loadJson(DB_ONCALL);
    if (!isset($data['team'])) $data['team'] = array();
    if (!isset($data['assignments'])) $data['assignments'] = array();
    return $data;
}

function saveOnCallData($data) {
    return saveJson(DB_ONCALL, $data);
}

function getOnCallTeam() {
    $data = getOnCallData();
    return $data['team'];
}

function setOnCallTeam($teamUserIds) {
    $data = getOnCallData();
    $data['team'] = $teamUserIds;
    return saveOnCallData($data);
}

function getOnCallAssignmentsForMonth($year, $month) {
    $data = getOnCallData();
    $result = array();
    $prefix = sprintf('%s-%02d-', $year, $month);
    foreach ($data['assignments'] as $a) {
        if (strpos($a['date'], $prefix) === 0) {
            $result[$a['date']] = $a['user_id'];
        }
    }
    return $result;
}

function getOnCallAssignmentsForRange($startDate, $endDate) {
    $data = getOnCallData();
    $result = array();
    foreach ($data['assignments'] as $a) {
        if ($a['date'] >= $startDate && $a['date'] <= $endDate) {
            $result[$a['date']] = $a['user_id'];
        }
    }
    return $result;
}

function getOnCallAssignment($date) {
    $data = getOnCallData();
    foreach ($data['assignments'] as $a) {
        if ($a['date'] === $date) return $a['user_id'];
    }
    return null;
}

function setOnCallAssignment($date, $userId) {
    $data = getOnCallData();
    $assignments = array();
    foreach ($data['assignments'] as $a) {
        if ($a['date'] !== $date) $assignments[] = $a;
    }
    $assignments[] = array('date' => $date, 'user_id' => $userId);
    $data['assignments'] = $assignments;
    return saveOnCallData($data);
}

function removeOnCallAssignment($date) {
    $data = getOnCallData();
    $assignments = array();
    foreach ($data['assignments'] as $a) {
        if ($a['date'] !== $date) $assignments[] = $a;
    }
    $data['assignments'] = $assignments;
    return saveOnCallData($data);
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

    list($sy, $sm, $sd) = explode('-', $startDate);
    list($ey, $em, $ed) = explode('-', $endDate);
    $startTs = mktime(0, 0, 0, (int)$sm, (int)$sd, (int)$sy);
    $endTs = mktime(0, 0, 0, (int)$em, (int)$ed, (int)$ey);

    // Find last assigned team member index from assignments before the range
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

    for ($ts = $startTs; $ts <= $endTs; $ts = $ts + 86400) {
        $dateStr = date('Y-m-d', $ts);
        $dow = (int)date('w', $ts);

        // Skip weekends
        if ($dow === 0 || $dow === 6) continue;
        // Skip holidays
        if (isset($holidayDates[$dateStr])) continue;
        // Skip already assigned
        if (isset($existingAssignments[$dateStr])) continue;

        $suggestions[$dateStr] = $team[$teamIdx];
        $teamIdx = ($teamIdx + 1) % $teamCount;
    }

    return $suggestions;
}

// Holidays functions
function getHolidays() {
    return loadJson(DB_HOLIDAYS);
}

function getHoliday($date) {
    $holidays = loadJson(DB_HOLIDAYS);
    foreach ($holidays as $h) {
        if ($h['date'] === $date) return $h;
    }
    return null;
}

function saveHoliday($date, $name, $isHalfDay = false) {
    $holidays = loadJson(DB_HOLIDAYS);
    $found = false;
    foreach ($holidays as &$h) {
        if ($h['date'] === $date) {
            $h['name'] = $name;
            $h['is_half_day'] = (bool)$isHalfDay;
            $found = true;
            break;
        }
    }
    if (!$found) {
        $holidays[] = array('date' => $date, 'name' => $name, 'is_half_day' => (bool)$isHalfDay);
    }
    return saveJson(DB_HOLIDAYS, $holidays);
}

function deleteHoliday($date) {
    $holidays = loadJson(DB_HOLIDAYS);
    $kept = array();
    foreach ($holidays as $h) {
        if ($h['date'] !== $date) $kept[] = $h;
    }
    return saveJson(DB_HOLIDAYS, $kept);
}

// Jira Tasks functions
function getJiraTasks($filters = array()) {
    $tasks = loadJson(DB_JIRA_TASKS);
    $users = loadJson(DB_USERS);
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u['name'];

    $result = array();
    foreach ($tasks as $t) {
        if (!empty($filters['search']) && stripos($t['title'], $filters['search']) === false && stripos($t['jira_link'], $filters['search']) === false) continue;
        if (!empty($filters['priority']) && $t['priority'] !== $filters['priority']) continue;
        if (!empty($filters['status']) && $t['status'] !== $filters['status']) continue;
        if (isset($filters['assigned_empty']) && $filters['assigned_empty']) {
            if (!empty($t['assigned_to'])) continue;
        }
        if (isset($filters['assigned_not_empty']) && $filters['assigned_not_empty']) {
            if (empty($t['assigned_to'])) continue;
        }

        $t['assigned_name'] = isset($userMap[$t['assigned_to']]) ? $userMap[$t['assigned_to']] : '';
        $result[] = $t;
    }

    usort($result, function($a, $b) {
        $order = array('HIGH' => 0, 'NORMAL' => 1, 'LOW' => 2);
        $pa = isset($order[$a['priority']]) ? $order[$a['priority']] : 1;
        $pb = isset($order[$b['priority']]) ? $order[$b['priority']] : 1;
        if ($pa !== $pb) return $pa - $pb;
        return strcmp($b['created_at'], $a['created_at']);
    });

    return $result;
}

function getJiraTaskById($id) {
    $tasks = loadJson(DB_JIRA_TASKS);
    foreach ($tasks as $t) {
        if ($t['id'] === $id) return $t;
    }
    return null;
}

function saveJiraTask($data) {
    $tasks = loadJson(DB_JIRA_TASKS);
    $found = false;
    foreach ($tasks as &$t) {
        if ($t['id'] === $data['id']) {
            foreach (array('jira_link', 'title', 'priority', 'assigned_to', 'assigned_at', 'status') as $f) {
                if (isset($data[$f])) $t[$f] = $data[$f];
            }
            $found = true;
            break;
        }
    }
    if (!$found) {
        $tasks[] = $data;
    }
    saveJson(DB_JIRA_TASKS, $tasks);
    return getJiraTaskById($data['id']);
}

function deleteJiraTask($id) {
    $tasks = loadJson(DB_JIRA_TASKS);
    $kept = array();
    foreach ($tasks as $t) {
        if ($t['id'] !== $id) $kept[] = $t;
    }
    saveJson(DB_JIRA_TASKS, $kept);
    return true;
}

/**
 * Get users with missing status for current week (Mon-Fri) and next week
 * Returns array of arrays: ['user' => user, 'missing_dates' => [dates]]
 */
function getUsersWithMissingStatus() {
    $users = getAllUsers(true);
    $statuses = loadJson(DB_STATUSES);
    $today = new DateTime();
    $currentWeekStart = clone $today;
    $currentWeekStart->modify('monday this week');
    $nextWeekStart = clone $currentWeekStart;
    $nextWeekStart->modify('+7 days');

    $result = array();
    $currentDates = array();
    $nextDates = array();

    // Generate current week dates (Mon-Fri)
    for ($i = 0; $i < 5; $i++) {
        $d = clone $currentWeekStart;
        $d->modify("+$i days");
        $currentDates[] = $d->format('Y-m-d');
    }

    // Generate next week dates (Mon-Fri)
    for ($i = 0; $i < 5; $i++) {
        $d = clone $nextWeekStart;
        $d->modify("+$i days");
        $nextDates[] = $d->format('Y-m-d');
    }

    $allTargetDates = array_merge($currentDates, $nextDates);

    foreach ($users as $user) {
        $userStatuses = array();
        foreach ($statuses as $s) {
            if ($s['user_id'] === $user['id']) {
                $userStatuses[] = substr($s['date'], 0, 10);
            }
        }

        $missingDates = array();
        foreach ($allTargetDates as $date) {
            if (!in_array($date, $userStatuses)) {
                $missingDates[] = $date;
            }
        }

        if (!empty($missingDates)) {
            $result[] = array(
                'user' => $user,
                'missing_dates' => $missingDates
            );
        }
    }

    return $result;
}

/**
 * Performans raporu: Dönem bazlı ortalama puanlar
 * @param string $periodId Dönem ID
 * @return array ['users' => [], 'criteria_avg' => [], 'summary' => []]
 */
function getPerformanceReport($periodId) {
    $evaluations = getEvaluations(array('period_id' => $periodId));
    $criteria = getEvaluationCriteria();
    $users = getAllUsers(true);
    
    $userMap = array();
    foreach ($users as $u) $userMap[$u['id']] = $u;
    
    $result = array(
        'users' => array(),
        'criteria_avg' => array(),
        'summary' => array()
    );
    
    if (empty($evaluations) || empty($criteria)) {
        return $result;
    }
    
    // Her kriter için toplam puanı hesapla
    $criteriaTotals = array();
    $criteriaCounts = array();
    foreach ($criteria as $c) {
        $criteriaTotals[$c['id']] = 0;
        $criteriaCounts[$c['id']] = 0;
    }
    
    // Rating dağılımı
    $ratingCounts = array(
        'Çok yetersiz' => 0,
        'Gelişime açık' => 0,
        'Beklentileri karşılıyor' => 0,
        'Beklentilerin üzerinde' => 0,
        'Üstün performans' => 0
    );
    
    $totalWeightedSum = 0;
    $evaluatedCount = 0;
    
    foreach ($evaluations as $e) {
        if (empty($e['scores'])) continue;
        
        $evalCount++;
        $evalResult = calculateWeightedEvaluation($e['scores'], $criteria);
        
        if ($evalResult['weighted_avg'] !== null) {
            $totalWeightedSum += $evalResult['weighted_avg'];
            $ratingCounts[$evalResult['rating']]++;
        }
        
        // Her kullanıcı için
        $userEval = array(
            'user' => isset($userMap[$e['user_id']]) ? $userMap[$e['user_id']] : array(),
            'evaluation' => $e,
            'weighted_avg' => $evalResult['weighted_avg'],
            'raw_avg' => $evalResult['raw_avg'],
            'rating' => $evalResult['rating']
        );
        $result['users'][] = $userEval;
        
        // Her kriter için toplam
        foreach ($e['scores'] as $criterionId => $score) {
            if (isset($criteriaTotals[$criterionId])) {
                $criteriaTotals[$criterionId] += (int)$score;
                $criteriaCounts[$criterionId]++;
            }
        }
    }
    
    // Kriter ortalamarını hesapla
    foreach ($criteria as $c) {
        if ($criteriaCounts[$c['id']] > 0) {
            $result['criteria_avg'][] = array(
                'criterion' => $c,
                'avg' => round($criteriaTotals[$c['id']] / $criteriaCounts[$c['id']], 2)
            );
        }
    }
    
    // Özet
    $result['summary'] = array(
        'total_evaluated' => $evaluatedCount,
        'average_weighted' => $evaluatedCount > 0 ? round($totalWeightedSum / $evaluatedCount, 2) : 0,
        'rating_distribution' => $ratingCounts
    );
    
    // Kullanıcıları ağırlıklı puana göre sırala
    usort($result['users'], create_function('$a, $b', '
        if ($a["weighted_avg"] === null && $b["weighted_avg"] === null) return 0;
        if ($a["weighted_avg"] === null) return 1;
        if ($b["weighted_avg"] === null) return -1;
        return ($b["weighted_avg"] > $a["weighted_avg"]) ? 1 : -1;
    '));
    
    return $result;
}

// Initialize on include
initDatabase();
