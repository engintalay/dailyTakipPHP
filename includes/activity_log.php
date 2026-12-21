<?php
/**
 * Activity/audit logging.
 * - logActivity(): manuel ayrintili log
 * - activity_log_auto(): config bootstrap tarafindan otomatik cagrilir
 */

function activity_log_client_ip() {
    if (function_exists('getClientIp')) return getClientIp();
    $ip = isset($_SERVER['REMOTE_ADDR']) ? $_SERVER['REMOTE_ADDR'] : '';
    return substr((string)$ip, 0, 64);
}

function activity_log_mask_value($key, $value) {
    $k = strtolower((string)$key);
    $sensitive = array('password', 'password_hash', 'current_password', 'new_password', 'confirm_password', 'csrf_token', 'token', 'x-agent-token', 'db_pass');
    foreach ($sensitive as $s) {
        if (strpos($k, $s) !== false) return '[REDACTED]';
    }
    if (is_string($value)) {
        if (strlen($value) > 500) return substr($value, 0, 500) . '...[truncated]';
        return $value;
    }
    if (is_scalar($value) || $value === null) return $value;
    return '[complex]';
}

function activity_log_sanitize_data($data, $depth = 0) {
    if ($depth > 4) return '[depth-limit]';
    if (!is_array($data)) return activity_log_mask_value('', $data);
    $out = array();
    $i = 0;
    foreach ($data as $k => $v) {
        if ($i++ > 80) { $out['...'] = '[truncated]'; break; }
        if (is_array($v)) $out[$k] = activity_log_sanitize_data($v, $depth + 1);
        else $out[$k] = activity_log_mask_value($k, $v);
    }
    return $out;
}

function activity_log_read_json_input() {
    if (array_key_exists('__activity_json_input', $GLOBALS)) return $GLOBALS['__activity_json_input'];
    $GLOBALS['__activity_json_input'] = null;
    $method = isset($_SERVER['REQUEST_METHOD']) ? $_SERVER['REQUEST_METHOD'] : '';
    if (!in_array($method, array('POST', 'PUT', 'PATCH', 'DELETE'), true)) return null;
    $ct = isset($_SERVER['CONTENT_TYPE']) ? strtolower((string)$_SERVER['CONTENT_TYPE']) : '';
    if (strpos($ct, 'application/json') === false) return null;
    $raw = @file_get_contents('php://input');
    if (!is_string($raw) || $raw === '') return null;
    $json = json_decode($raw, true);
    if (is_array($json)) $GLOBALS['__activity_json_input'] = $json;
    return $GLOBALS['__activity_json_input'];
}

function activity_log_request_details() {
    $details = array();

    $method = isset($_SERVER['REQUEST_METHOD']) ? $_SERVER['REQUEST_METHOD'] : '';
    if (!empty($_GET)) {
        $details['query'] = activity_log_sanitize_data($_GET);
    }

    if (in_array($method, array('POST', 'PUT', 'PATCH', 'DELETE'), true)) {
        if (!empty($_POST)) {
            $details['form'] = activity_log_sanitize_data($_POST);
        }
        if (!empty($_FILES)) {
            $files = array();
            foreach ($_FILES as $k => $f) {
                if (is_array($f) && isset($f['name'])) {
                    $files[$k] = array(
                        'name' => is_array($f['name']) ? array_values($f['name']) : $f['name'],
                        'type' => isset($f['type']) ? $f['type'] : '',
                        'size' => isset($f['size']) ? $f['size'] : 0,
                        'error' => isset($f['error']) ? $f['error'] : 0,
                    );
                }
            }
            if (!empty($files)) $details['files'] = activity_log_sanitize_data($files);
        }
        $json = activity_log_read_json_input();
        if (is_array($json)) {
            $details['json'] = activity_log_sanitize_data($json);
        }
    }

    $action = '';
    if (isset($_POST['action'])) $action = (string)$_POST['action'];
    elseif (isset($_GET['action'])) $action = (string)$_GET['action'];
    else {
        $json = activity_log_read_json_input();
        if (is_array($json) && isset($json['action'])) $action = (string)$json['action'];
    }
    if ($action !== '') $details['action_param'] = preg_replace('/[^a-zA-Z0-9_\-]/', '', $action);

    return $details;
}

function activity_log_guess_action() {
    $method = isset($_SERVER['REQUEST_METHOD']) ? $_SERVER['REQUEST_METHOD'] : 'CLI';
    $uri = isset($_SERVER['REQUEST_URI']) ? $_SERVER['REQUEST_URI'] : '';
    $path = parse_url($uri, PHP_URL_PATH);
    if (!is_string($path)) $path = '';
    $script = isset($_SERVER['SCRIPT_NAME']) ? $_SERVER['SCRIPT_NAME'] : $path;
    $base = basename((string)$script);

    $actionParam = '';
    if (isset($_POST['action'])) $actionParam = trim((string)$_POST['action']);
    elseif (isset($_GET['action'])) $actionParam = trim((string)$_GET['action']);

    $name = preg_replace('/\\.php$/', '', $base);
    $name = str_replace('-', '_', $name);

    if ($actionParam !== '') {
        $actionParam = preg_replace('/[^a-zA-Z0-9_\\-]/', '', $actionParam);
        return strtolower($method) . '.' . $name . '.' . $actionParam;
    }
    return strtolower($method) . '.' . $name;
}

function activity_log_should_skip() {
    if (PHP_SAPI === 'cli') return true;
    if (empty($_SERVER['REQUEST_METHOD'])) return true;

    $uri = isset($_SERVER['REQUEST_URI']) ? $_SERVER['REQUEST_URI'] : '';
    $path = parse_url($uri, PHP_URL_PATH);
    if (!is_string($path)) $path = '';

    // static assets
    if (preg_match('#\.(css|js|png|jpg|jpeg|gif|svg|ico|woff2?|ttf|map)(\?|$)#i', $path)) return true;

    return false;
}

function logActivity($action, $entityType = '', $entityId = '', $details = null) {
    if (!function_exists('db_pdo_insert_activity_log')) return false;
    if (!isset($_SERVER['REQUEST_METHOD'])) return false;

    $user = null;
    if (function_exists('getCurrentUser')) {
        try { $user = getCurrentUser(); } catch (Exception $e) { $user = null; }
    }
    if (!$user && isset($_SESSION['user_id'])) {
        $user = array(
            'id' => $_SESSION['user_id'],
            'name' => isset($_SESSION['user_name']) ? $_SESSION['user_name'] : '',
            'email' => isset($_SESSION['user_email']) ? $_SESSION['user_email'] : '',
            'role' => isset($_SESSION['role']) ? $_SESSION['role'] : '',
        );
    }

    $projectId = null;
    if (isset($_SESSION['project_id']) && $_SESSION['project_id']) $projectId = (int)$_SESSION['project_id'];

    $ua = isset($_SERVER['HTTP_USER_AGENT']) ? (string)$_SERVER['HTTP_USER_AGENT'] : '';
    if (strlen($ua) > 1000) $ua = substr($ua, 0, 1000);

    $uri = isset($_SERVER['REQUEST_URI']) ? (string)$_SERVER['REQUEST_URI'] : '';
    if (strlen($uri) > 2000) $uri = substr($uri, 0, 2000);

    $detailStr = '';
    if (is_array($details)) {
        $detailStr = json_encode(activity_log_sanitize_data($details), JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    } elseif ($details !== null) {
        $detailStr = (string)$details;
    }
    if (!is_string($detailStr)) $detailStr = '';
    if (strlen($detailStr) > 8000) $detailStr = substr($detailStr, 0, 8000) . '...[truncated]';

    try {
        db_pdo_insert_activity_log(array(
            'project_id' => $projectId,
            'user_id' => $user && isset($user['id']) ? $user['id'] : null,
            'user_name' => $user && isset($user['name']) ? $user['name'] : '',
            'user_email' => $user && isset($user['email']) ? $user['email'] : '',
            'user_role' => $user && isset($user['role']) ? $user['role'] : '',
            'ip_address' => activity_log_client_ip(),
            'method' => isset($_SERVER['REQUEST_METHOD']) ? $_SERVER['REQUEST_METHOD'] : '',
            'path' => $uri,
            'action' => substr((string)$action, 0, 100),
            'entity_type' => substr((string)$entityType, 0, 100),
            'entity_id' => substr((string)$entityId, 0, 100),
            'details' => $detailStr,
            'user_agent' => $ua,
        ));
        return true;
    } catch (Exception $e) {
        error_log('activity log: ' . $e->getMessage());
        return false;
    }
}

function activity_log_auto() {
    if (activity_log_should_skip()) return;
    // Aynı requestte birden fazla kez include edilirse tekrar yazma
    if (!empty($GLOBALS['__activity_log_done'])) return;
    $GLOBALS['__activity_log_done'] = true;

    $action = activity_log_guess_action();
    $details = activity_log_request_details();
    logActivity($action, '', '', $details);
}
