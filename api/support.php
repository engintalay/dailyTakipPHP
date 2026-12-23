<?php
/**
 * Destek & Talep API
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

header('Content-Type: application/json; charset=utf-8');

$currentUser = requireLogin();
$effectiveUserId = $currentUser['id'];
$isAdmin = isAdmin($currentUser);
$method = $_SERVER['REQUEST_METHOD'];

function support_input_text($input, $key) {
    return (isset($input[$key]) && is_scalar($input[$key])) ? trim((string)$input[$key]) : '';
}

function support_limit_text($value, $max) {
    if (function_exists('mb_substr')) return mb_substr($value, 0, $max, 'UTF-8');
    return substr($value, 0, $max);
}

function support_find_project_user($userId) {
    if (!$userId) return null;
    $users = function_exists('getAllUsersGlobal') ? getAllUsersGlobal(true) : getAllUsers(true);
    foreach ($users as $u) {
        if (isset($u['id']) && $u['id'] === $userId) return $u;
    }
    return null;
}

function support_valid_date($value) {
    if ($value === '') return true;
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $value)) return false;
    $dt = DateTime::createFromFormat('Y-m-d', $value);
    return $dt && $dt->format('Y-m-d') === $value;
}

function support_collect_upload_files() {
    $files = array();
    if (empty($_FILES['attachments'])) return $files;

    $f = $_FILES['attachments'];
    if (!is_array($f['name'])) {
        $f = array(
            'name' => array($f['name']),
            'type' => array($f['type']),
            'tmp_name' => array($f['tmp_name']),
            'error' => array($f['error']),
            'size' => array($f['size'])
        );
    }

    $count = count($f['name']);
    for ($i = 0; $i < $count; $i++) {
        $err = isset($f['error'][$i]) ? (int)$f['error'][$i] : UPLOAD_ERR_NO_FILE;
        if ($err === UPLOAD_ERR_NO_FILE) continue;
        $files[] = array(
            'name' => isset($f['name'][$i]) ? $f['name'][$i] : '',
            'tmp_name' => isset($f['tmp_name'][$i]) ? $f['tmp_name'][$i] : '',
            'error' => $err,
            'size' => isset($f['size'][$i]) ? (int)$f['size'][$i] : 0
        );
    }
    return $files;
}

function support_validate_upload_file($file) {
    $allowed = array(
        'jpg' => array('image/jpeg'),
        'jpeg' => array('image/jpeg'),
        'png' => array('image/png'),
        'gif' => array('image/gif'),
        'webp' => array('image/webp'),
        'pdf' => array('application/pdf')
    );
    $maxSize = 5 * 1024 * 1024;

    if ($file['error'] !== UPLOAD_ERR_OK) {
        if ($file['error'] === UPLOAD_ERR_INI_SIZE || $file['error'] === UPLOAD_ERR_FORM_SIZE) {
            return array('error' => 'Dosya boyutu sunucu limitini aşıyor.');
        }
        return array('error' => 'Dosya yüklenemedi (kod ' . (int)$file['error'] . ').');
    }
    if (!is_uploaded_file($file['tmp_name'])) {
        return array('error' => 'Geçersiz dosya yükleme.');
    }
    if ($file['size'] <= 0) {
        return array('error' => 'Boş dosya yüklenemez.');
    }
    if ($file['size'] > $maxSize) {
        return array('error' => 'Dosya boyutu en fazla 5 MB olabilir.');
    }

    $originalName = basename((string)$file['name']);
    $originalName = preg_replace('/[\x00-\x1F\x7F]/', '', $originalName);
    $ext = strtolower(pathinfo($originalName, PATHINFO_EXTENSION));
    if (!isset($allowed[$ext])) {
        return array('error' => 'Desteklenmeyen dosya türü. İzin verilenler: JPG, PNG, GIF, WEBP, PDF.');
    }
    if ($originalName === '') $originalName = 'ek.' . $ext;
    $originalName = support_limit_text($originalName, 180);

    $mime = $allowed[$ext][0];
    if (class_exists('finfo')) {
        $finfo = new finfo(FILEINFO_MIME_TYPE);
        $detected = $finfo->file($file['tmp_name']);
        if ($detected && !in_array($detected, $allowed[$ext], true)) {
            return array('error' => 'Dosya içeriği uzantısıyla uyuşmuyor.');
        }
        if ($detected) $mime = $detected;
    }

    return array(
        'ok' => true,
        'name' => $originalName,
        'ext' => $ext,
        'mime' => $mime,
        'size' => (int)$file['size'],
        'tmp_name' => $file['tmp_name']
    );
}

function support_validate_upload_list() {
    $rawFiles = support_collect_upload_files();
    if (count($rawFiles) > 10) {
        return array('error' => 'Tek seferde en fazla 10 dosya yükleyebilirsiniz.');
    }
    $validated = array();
    foreach ($rawFiles as $file) {
        $check = support_validate_upload_file($file);
        if (isset($check['error'])) return array('error' => $check['error']);
        $validated[] = $check;
    }
    return array('files' => $validated);
}

function support_save_uploads($requestId, $userId, $validatedFiles) {
    $warnings = array();
    if (empty($validatedFiles)) return $warnings;

    $dir = rtrim(UPLOAD_DIR, '/\\') . '/support';
    if (!is_dir($dir)) {
        if (!@mkdir($dir, 0755, true) && !is_dir($dir)) {
            return array('Ek dosya klasörü oluşturulamadı.');
        }
    }

    foreach ($validatedFiles as $file) {
        $stored = generateId() . '.' . $file['ext'];
        $dest = $dir . '/' . $stored;
        if (!move_uploaded_file($file['tmp_name'], $dest)) {
            $warnings[] = $file['name'] . ' kaydedilemedi.';
            continue;
        }
        @chmod($dest, 0644);
        createSupportAttachment(
            generateId(),
            $requestId,
            $file['name'],
            $stored,
            $file['mime'],
            $file['size'],
            $userId
        );
    }
    return $warnings;
}

function support_log_changes($old, $new, $userId) {
    if (!$old || !$new) return;

    if (isset($new['status']) && $new['status'] !== $old['status']) {
        addSupportRequestComment(
            $new['id'],
            $userId,
            'Durum: ' . getSupportStatusLabel($old['status']) . ' → ' . getSupportStatusLabel($new['status']),
            'STATUS'
        );
    }

    $oldAssignee = isset($old['assignee_id']) ? $old['assignee_id'] : '';
    $newAssignee = isset($new['assignee_id']) ? $new['assignee_id'] : '';
    if ($oldAssignee !== $newAssignee) {
        $oldName = ($oldAssignee !== '' && !empty($old['assignee_name'])) ? $old['assignee_name'] : 'Atanmamış';
        $newName = ($newAssignee !== '' && !empty($new['assignee_name'])) ? $new['assignee_name'] : 'Atanmamış';
        addSupportRequestComment(
            $new['id'],
            $userId,
            'Atama: ' . $oldName . ' → ' . $newName,
            'ASSIGNEE'
        );
    }

    if (isset($new['priority']) && $new['priority'] !== $old['priority']) {
        addSupportRequestComment(
            $new['id'],
            $userId,
            'Öncelik: ' . getSupportPriorityLabel($old['priority']) . ' → ' . getSupportPriorityLabel($new['priority']),
            'PRIORITY'
        );
    }

    $oldDue = isset($old['due_date']) ? $old['due_date'] : '';
    $newDue = isset($new['due_date']) ? $new['due_date'] : '';
    if ($oldDue !== $newDue) {
        $oldLabel = $oldDue !== '' ? formatDateShort($oldDue) : 'Belirtilmemiş';
        $newLabel = $newDue !== '' ? formatDateShort($newDue) : 'Belirtilmemiş';
        addSupportRequestComment(
            $new['id'],
            $userId,
            'Son tarih: ' . $oldLabel . ' → ' . $newLabel,
            'DUE_DATE'
        );
    }
}

if ($method === 'GET') {
    if (!empty($_GET['id'])) {
        $request = getSupportRequestById($_GET['id']);
        if (!$request) jsonResponse(array('error' => 'Talep bulunamadı'), 404);
        jsonResponse(array('success' => true, 'request' => $request));
    }

    $filters = array();
    if (!empty($_GET['status'])) $filters['status'] = $_GET['status'];
    if (!empty($_GET['type'])) $filters['type'] = $_GET['type'];
    if (!empty($_GET['priority'])) $filters['priority'] = $_GET['priority'];
    if (!empty($_GET['module'])) $filters['module'] = $_GET['module'];
    if (!empty($_GET['assignee'])) $filters['assignee_id'] = $_GET['assignee'];
    if (!empty($_GET['open'])) $filters['open_only'] = true;
    if (!empty($_GET['search'])) $filters['search'] = $_GET['search'];
    jsonResponse(array('success' => true, 'requests' => getSupportRequests($filters)));
}

if ($method !== 'POST') {
    jsonResponse(array('error' => 'Method not allowed'), 405);
}

$input = $_POST;
if (empty($input)) {
    $json = json_decode(file_get_contents('php://input'), true);
    if (is_array($json)) $input = $json;
}
if (!$input || empty($input['action'])) {
    jsonResponse(array('error' => 'Geçersiz istek'), 400);
}

$csrf = isset($input['csrf_token']) ? $input['csrf_token'] : '';
if (!verifyCsrfToken($csrf)) {
    jsonResponse(array('error' => 'Invalid CSRF token'), 403);
}

$action = $input['action'];

if ($action === 'create') {
    $title = support_input_text($input, 'title');
    $description = support_input_text($input, 'description');
    if ($title === '' || $description === '') {
        jsonResponse(array('error' => 'Başlık ve açıklama gerekli'), 400);
    }
    $title = support_limit_text($title, 255);

    $type = support_input_text($input, 'type');
    if (!array_key_exists($type, getSupportTypeLabels())) $type = 'BUG';

    $environment = support_input_text($input, 'environment');
    if (!array_key_exists($environment, getSupportEnvironmentLabels())) $environment = 'TEST';

    $priority = support_input_text($input, 'priority');
    if (!array_key_exists($priority, getSupportPriorityLabels())) $priority = 'NORMAL';

    $assigneeId = '';
    if ($isAdmin) {
        $requestedAssignee = support_input_text($input, 'assignee_id');
        if ($requestedAssignee !== '') {
            $validUser = support_find_project_user($requestedAssignee);
            if ($validUser) $assigneeId = $validUser['id'];
        }
    }

    $dueDate = '';
    if ($isAdmin) {
        $requestedDue = support_input_text($input, 'due_date');
        if (support_valid_date($requestedDue)) $dueDate = $requestedDue;
    }

    $uploadCheck = support_validate_upload_list();
    if (isset($uploadCheck['error'])) {
        jsonResponse(array('error' => $uploadCheck['error']), 400);
    }

    $data = array(
        'type' => $type,
        'title' => $title,
        'module' => support_limit_text(support_input_text($input, 'module'), 100),
        'environment' => $environment,
        'priority' => $priority,
        'description' => $description,
        'steps_to_reproduce' => support_input_text($input, 'steps_to_reproduce'),
        'expected_result' => support_input_text($input, 'expected_result'),
        'actual_result' => support_input_text($input, 'actual_result'),
        'business_rules' => support_input_text($input, 'business_rules'),
        'acceptance_criteria' => support_input_text($input, 'acceptance_criteria'),
        'related_files' => support_input_text($input, 'related_files'),
        'reference_link' => support_input_text($input, 'reference_link'),
        'reporter_id' => $effectiveUserId,
        'assignee_id' => $assigneeId,
        'due_date' => $dueDate
    );

    $created = createSupportRequest(generateId(), $data);
    if (!$created) jsonResponse(array('error' => 'Talep oluşturulamadı'), 500);

    addSupportRequestComment($created['id'], $effectiveUserId, 'Talep oluşturuldu.', 'CREATED');
    $warnings = support_save_uploads($created['id'], $effectiveUserId, $uploadCheck['files']);

    $fresh = getSupportRequestById($created['id']);
    $response = array_merge($fresh, array('success' => true));
    if (!empty($warnings)) $response['warning'] = implode(' ', $warnings);
    jsonResponse($response);
}

$requestId = isset($input['request_id']) ? $input['request_id'] : (isset($input['id']) ? $input['id'] : '');
$request = $requestId ? getSupportRequestById($requestId) : null;

if ($action === 'delete_attachment') {
    $attachmentId = isset($input['attachment_id']) ? $input['attachment_id'] : '';
    if (!$attachmentId) jsonResponse(array('error' => 'Ek bulunamadı'), 404);
    $attachment = getSupportAttachmentById($attachmentId);
    if (!$attachment) jsonResponse(array('error' => 'Ek bulunamadı'), 404);
    $parentRequest = getSupportRequestById($attachment['request_id']);
    if (!$parentRequest) jsonResponse(array('error' => 'Talep bulunamadı'), 404);
    if (!canDeleteSupportAttachment($attachment, $parentRequest, $currentUser)) {
        jsonResponse(array('error' => 'Bu eki silme yetkiniz yok'), 403);
    }

    $path = rtrim(UPLOAD_DIR, '/\\') . '/support/' . basename($attachment['file_path']);
    if (is_file($path)) @unlink($path);
    deleteSupportAttachment($attachment['id']);
    jsonResponse(array('success' => true));
}

if (!$request) {
    jsonResponse(array('error' => 'Talep bulunamadı'), 404);
}

if ($action === 'delete') {
    if (!canDeleteSupportRequest($request, $currentUser)) {
        jsonResponse(array('error' => 'Bu talebi silme yetkiniz yok'), 403);
    }
    foreach (getSupportRequestAttachments($request['id']) as $att) {
        $path = rtrim(UPLOAD_DIR, '/\\') . '/support/' . basename($att['file_path']);
        if (is_file($path)) @unlink($path);
    }
    deleteSupportRequest($request['id']);
    jsonResponse(array('success' => true));
}

if ($action === 'comment') {
    $comment = support_input_text($input, 'comment');
    if ($comment === '') jsonResponse(array('error' => 'Yorum boş olamaz'), 400);
    $comment = support_limit_text($comment, 5000);
    addSupportRequestComment($request['id'], $effectiveUserId, $comment, 'COMMENT');
    updateSupportRequest($request['id'], array());
    jsonResponse(array('success' => true));
}

if ($action === 'upload_attachments') {
    if (!canEditSupportRequest($request, $currentUser)) {
        jsonResponse(array('error' => 'Bu talebe ek ekleme yetkiniz yok'), 403);
    }
    $uploadCheck = support_validate_upload_list();
    if (isset($uploadCheck['error'])) {
        jsonResponse(array('error' => $uploadCheck['error']), 400);
    }
    if (empty($uploadCheck['files'])) {
        jsonResponse(array('error' => 'Dosya seçilmedi'), 400);
    }
    $warnings = support_save_uploads($request['id'], $effectiveUserId, $uploadCheck['files']);
    updateSupportRequest($request['id'], array());
    $response = array('success' => true);
    if (!empty($warnings)) $response['warning'] = implode(' ', $warnings);
    jsonResponse($response);
}

if ($action === 'update') {
    if (!canEditSupportRequest($request, $currentUser)) {
        jsonResponse(array('error' => 'Bu talebi düzenleme yetkiniz yok'), 403);
    }

    $data = array();
    $baseFields = array(
        'description', 'steps_to_reproduce', 'expected_result', 'actual_result',
        'business_rules', 'acceptance_criteria', 'related_files', 'reference_link'
    );

    if (array_key_exists('title', $input)) {
        $title = support_input_text($input, 'title');
        if ($title === '') jsonResponse(array('error' => 'Başlık gerekli'), 400);
        $data['title'] = support_limit_text($title, 255);
    }
    if (array_key_exists('description', $input)) {
        $description = support_input_text($input, 'description');
        if ($description === '') jsonResponse(array('error' => 'Açıklama gerekli'), 400);
        $data['description'] = $description;
    }
    if (array_key_exists('type', $input)) {
        $type = support_input_text($input, 'type');
        if (!array_key_exists($type, getSupportTypeLabels())) jsonResponse(array('error' => 'Geçersiz talep türü'), 400);
        $data['type'] = $type;
    }
    if (array_key_exists('environment', $input)) {
        $env = support_input_text($input, 'environment');
        if (!array_key_exists($env, getSupportEnvironmentLabels())) jsonResponse(array('error' => 'Geçersiz ortam'), 400);
        $data['environment'] = $env;
    }
    if (array_key_exists('module', $input)) {
        $data['module'] = support_limit_text(support_input_text($input, 'module'), 100);
    }
    foreach ($baseFields as $field) {
        if (array_key_exists($field, $input)) $data[$field] = support_input_text($input, $field);
    }

    if (canManageSupportRequest($request, $currentUser)) {
        if (array_key_exists('status', $input)) {
            $status = support_input_text($input, 'status');
            if (!array_key_exists($status, getSupportStatusLabels())) jsonResponse(array('error' => 'Geçersiz durum'), 400);
            $data['status'] = $status;
        }
        if (array_key_exists('priority', $input)) {
            $priority = support_input_text($input, 'priority');
            if (!array_key_exists($priority, getSupportPriorityLabels())) jsonResponse(array('error' => 'Geçersiz öncelik'), 400);
            $data['priority'] = $priority;
        }
        if (array_key_exists('assignee_id', $input)) {
            $assigneeId = support_input_text($input, 'assignee_id');
            if ($assigneeId !== '') {
                $validUser = support_find_project_user($assigneeId);
                if (!$validUser) jsonResponse(array('error' => 'Geçersiz kullanıcı'), 400);
                $assigneeId = $validUser['id'];
            }
            $data['assignee_id'] = $assigneeId;
        }
        if (array_key_exists('due_date', $input)) {
            $dueDate = support_input_text($input, 'due_date');
            if (!support_valid_date($dueDate)) jsonResponse(array('error' => 'Geçersiz son tarih'), 400);
            $data['due_date'] = $dueDate;
        }
        if (array_key_exists('resolution_note', $input)) {
            $data['resolution_note'] = support_input_text($input, 'resolution_note');
        }
    }

    $uploadCheck = support_validate_upload_list();
    if (isset($uploadCheck['error'])) {
        jsonResponse(array('error' => $uploadCheck['error']), 400);
    }

    $updated = updateSupportRequest($request['id'], $data);
    support_log_changes($request, $updated, $effectiveUserId);
    $warnings = support_save_uploads($request['id'], $effectiveUserId, $uploadCheck['files']);
    updateSupportRequest($request['id'], array());

    $fresh = getSupportRequestById($request['id']);
    $response = array_merge($fresh, array('success' => true));
    if (!empty($warnings)) $response['warning'] = implode(' ', $warnings);
    jsonResponse($response);
}

if ($action === 'manage') {
    if (!canManageSupportRequest($request, $currentUser)) {
        jsonResponse(array('error' => 'Takip bilgilerini güncelleme yetkiniz yok'), 403);
    }

    $data = array();
    if (array_key_exists('status', $input)) {
        $status = support_input_text($input, 'status');
        if (!array_key_exists($status, getSupportStatusLabels())) jsonResponse(array('error' => 'Geçersiz durum'), 400);
        $data['status'] = $status;
    }
    if (array_key_exists('priority', $input)) {
        $priority = support_input_text($input, 'priority');
        if (!array_key_exists($priority, getSupportPriorityLabels())) jsonResponse(array('error' => 'Geçersiz öncelik'), 400);
        $data['priority'] = $priority;
    }
    if (array_key_exists('assignee_id', $input)) {
        $assigneeId = support_input_text($input, 'assignee_id');
        if ($assigneeId !== '') {
            $validUser = support_find_project_user($assigneeId);
            if (!$validUser) jsonResponse(array('error' => 'Geçersiz kullanıcı'), 400);
            $assigneeId = $validUser['id'];
        }
        $data['assignee_id'] = $assigneeId;
    }
    if (array_key_exists('due_date', $input)) {
        $dueDate = support_input_text($input, 'due_date');
        if (!support_valid_date($dueDate)) jsonResponse(array('error' => 'Geçersiz son tarih'), 400);
        $data['due_date'] = $dueDate;
    }
    if (array_key_exists('resolution_note', $input)) {
        $data['resolution_note'] = support_input_text($input, 'resolution_note');
    }

    if (empty($data)) jsonResponse(array('error' => 'Güncellenecek alan yok'), 400);

    $updated = updateSupportRequest($request['id'], $data);
    support_log_changes($request, $updated, $effectiveUserId);
    updateSupportRequest($request['id'], array());

    $fresh = getSupportRequestById($request['id']);
    $response = array_merge($fresh, array('success' => true));
    jsonResponse($response);
}

jsonResponse(array('error' => 'Geçersiz işlem'), 400);
