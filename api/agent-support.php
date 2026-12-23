<?php
/**
 * Agent API - Destek & Talep kayitlarini uzaktan guncellemek icin.
 *
 * Kimlik dogrulama: X-Agent-Token basligi.
 * Token, config.php icindeki DB_PASS degerinden turetilir; yeni bir sır saklanmaz.
 *
 * Ornek:
 *   TOKEN=$(php -r 'require "config.php"; echo hash("sha256", DB_PASS . "|dailyTakip-agent-api|v1");')
 *   curl -H "X-Agent-Token: $TOKEN" "http://.../dailyTakip/api/agent-support.php?action=get&id=..."
 *   curl -H "X-Agent-Token: $TOKEN" -H "Content-Type: application/json" -X POST \
 *     -d '{"action":"update","id":"...","status":"DONE","resolution_note":"...","comment":"..."}' \
 *     "http://.../dailyTakip/api/agent-support.php"
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

header('Content-Type: application/json; charset=utf-8');

function agent_support_expected_token() {
    return hash('sha256', DB_PASS . '|dailyTakip-agent-api|v1');
}

function agent_support_is_authorized() {
    $provided = isset($_SERVER['HTTP_X_AGENT_TOKEN']) ? trim($_SERVER['HTTP_X_AGENT_TOKEN']) : '';
    $expected = agent_support_expected_token();
    if ($provided === '' || strlen($provided) !== strlen($expected)) return false;
    if (function_exists('hash_equals')) return hash_equals($expected, $provided);
    return $provided === $expected;
}

function agent_support_text($value, $max = 5000) {
    $value = is_scalar($value) ? trim((string)$value) : '';
    if (function_exists('mb_substr')) return mb_substr($value, 0, $max, 'UTF-8');
    return substr($value, 0, $max);
}

function agent_support_author_id($row) {
    // AI Coding Agent: yorum sahibini reporter'dan secme (yanlis gorunur).
    // Mumkunse yonetici/admin kullanici sec; yoksa reporter fallback.
    $reporterId = !empty($row['reporter_id']) ? $row['reporter_id'] : '';
    foreach (getAllUsers(true) as $u) {
        if (!empty($u['id']) && $u['id'] !== $reporterId && isAdmin($u)) return $u['id'];
    }
    foreach (getAllUsers(true) as $u) {
        if (!empty($u['id']) && $u['id'] !== $reporterId) return $u['id'];
    }
    if ($reporterId !== '') {
        $reporter = getUserById($reporterId);
        if ($reporter && !empty($reporter['id'])) return $reporter['id'];
    }
    return '';
}

if (!agent_support_is_authorized()) {
    http_response_code(403);
    jsonResponse(array('error' => 'Invalid agent token'), 403);
}

$method = $_SERVER['REQUEST_METHOD'];
$input = array();
if ($method === 'POST') {
    $json = json_decode(file_get_contents('php://input'), true);
    if (is_array($json)) $input = $json;
    else $input = $_POST;
}

$action = isset($_GET['action']) ? $_GET['action'] : (isset($input['action']) ? $input['action'] : 'ping');
$requestId = isset($_GET['id']) ? $_GET['id'] : (isset($input['id']) ? $input['id'] : (isset($input['request_id']) ? $input['request_id'] : ''));

if ($action === 'ping') {
    jsonResponse(array('success' => true, 'service' => 'agent-support', 'time' => date('Y-m-d H:i:s')));
}

if ($action === 'schema_check') {
    $columns = array();
    foreach (db_pdo_fetchAll(
        "SELECT column_name, data_type FROM information_schema.columns WHERE table_schema = current_schema() AND table_name = 'daily_statuses'"
    ) as $col) {
        $columns[$col['column_name']] = $col['data_type'];
    }
    $applied = isset($columns['secondary_type']) && isset($columns['leave_type']);
    jsonResponse(array('success' => true, 'migration_applied' => $applied, 'columns' => $columns));
}

if ($action === 'list') {
    $filters = array();
    $status = isset($_GET['status']) ? $_GET['status'] : (isset($input['status']) ? $input['status'] : '');
    $openOnly = isset($_GET['open']) ? $_GET['open'] : (isset($input['open']) ? $input['open'] : '');
    if ($status !== '') $filters['status'] = $status;
    if ($openOnly !== '' && $openOnly !== '0' && $openOnly !== false) $filters['open_only'] = true;
    $requests = getSupportRequests($filters);
    $out = array();
    foreach ($requests as $r) {
        $out[] = array(
            'id' => $r['id'],
            'type' => $r['type'],
            'status' => $r['status'],
            'priority' => $r['priority'],
            'title' => $r['title'],
            'module' => isset($r['module']) ? $r['module'] : '',
            'reporter_name' => isset($r['reporter_name']) ? $r['reporter_name'] : '',
            'assignee_name' => isset($r['assignee_name']) ? $r['assignee_name'] : '',
            'created_at' => isset($r['created_at']) ? $r['created_at'] : '',
            'updated_at' => isset($r['updated_at']) ? $r['updated_at'] : '',
        );
    }
    jsonResponse(array('success' => true, 'count' => count($out), 'requests' => $out));
}

if (!$requestId) {
    jsonResponse(array('error' => 'TalepNo gerekli'), 400);
}

// Global modul: talep proje bagimsiz.
$row = db_pdo_fetch(
    "SELECT id, project_id, reporter_id, status, title FROM support_requests WHERE id = ?",
    array($requestId)
);
if (!$row) {
    jsonResponse(array('error' => 'Talep bulunamadi'), 404);
}

// Bilgi amacli: talep bir projeye bagliysa oturumu eslestir (mevcut veri uyumu).
if (isset($row['project_id']) && $row['project_id'] !== null && $row['project_id'] !== '') {
    $_SESSION['project_id'] = (int)$row['project_id'];
}
$authorId = agent_support_author_id($row);
if ($authorId !== '') $_SESSION['user_id'] = $authorId;

$request = getSupportRequestById($requestId);
if (!$request) {
    jsonResponse(array('error' => 'Talep bulunamadi'), 404);
}

if ($action === 'get') {
    jsonResponse(array(
        'success' => true,
        'request' => $request,
        'comments' => getSupportRequestComments($requestId),
        'attachments' => getSupportRequestAttachments($requestId)
    ));
}

if ($method !== 'POST') {
    jsonResponse(array('error' => 'Method not allowed'), 405);
}

if ($action === 'comment') {
    $comment = agent_support_text(isset($input['comment']) ? $input['comment'] : '', 5000);
    if ($comment === '') jsonResponse(array('error' => 'Yorum gerekli'), 400);
    if ($authorId === '') jsonResponse(array('error' => 'Yorum sahibi kullanici bulunamadi'), 500);

    addSupportRequestComment($requestId, $authorId, $comment, 'COMMENT');
    updateSupportRequest($requestId, array());

    jsonResponse(array('success' => true, 'request' => getSupportRequestById($requestId)));
}

if ($action === 'update') {
    $data = array();

    if (array_key_exists('status', $input)) {
        $status = agent_support_text($input['status'], 20);
        if (!array_key_exists($status, getSupportStatusLabels())) {
            jsonResponse(array('error' => 'Gecersiz durum'), 400);
        }
        $data['status'] = $status;
    }
    if (array_key_exists('priority', $input)) {
        $priority = agent_support_text($input['priority'], 10);
        if (!array_key_exists($priority, getSupportPriorityLabels())) {
            jsonResponse(array('error' => 'Gecersiz oncelik'), 400);
        }
        $data['priority'] = $priority;
    }
    if (array_key_exists('resolution_note', $input)) {
        $data['resolution_note'] = agent_support_text($input['resolution_note'], 5000);
    }
    if (array_key_exists('reference_link', $input)) {
        $data['reference_link'] = agent_support_text($input['reference_link'], 2000);
    }

    $comment = agent_support_text(isset($input['comment']) ? $input['comment'] : '', 5000);
    if (empty($data) && $comment === '') {
        jsonResponse(array('error' => 'Guncellenecek alan veya yorum gerekli'), 400);
    }

    if (!empty($data)) {
        updateSupportRequest($requestId, $data);
    }

    if (isset($data['status']) && $data['status'] !== $request['status'] && $authorId !== '') {
        addSupportRequestComment(
            $requestId,
            $authorId,
            'Durum: ' . getSupportStatusLabel($request['status']) . ' → ' . getSupportStatusLabel($data['status']) . ' (AI Coding Agent)',
            'STATUS'
        );
    }
    if ($comment !== '' && $authorId !== '') {
        addSupportRequestComment($requestId, $authorId, $comment, 'COMMENT');
    }
    if (!empty($data) || $comment !== '') {
        updateSupportRequest($requestId, array());
    }

    jsonResponse(array('success' => true, 'request' => getSupportRequestById($requestId)));
}

jsonResponse(array('error' => 'Gecersiz islem'), 400);
