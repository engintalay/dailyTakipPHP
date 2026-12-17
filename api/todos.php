<?php
/**
 * Todo API
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

header('Content-Type: application/json; charset=utf-8');
$currentUser = requireLogin();
$userId = $currentUser['id'];
$method = $_SERVER['REQUEST_METHOD'];

if ($method === 'GET') {
    $filters = array('include_done' => isset($_GET['include_done']) ? $_GET['include_done'] : '');
    if (!empty($_GET['status'])) $filters['status'] = $_GET['status'];
    if (!empty($_GET['assigned_to'])) $filters['assigned_to'] = $_GET['assigned_to'];
    jsonResponse(getTodos($filters));
}

if ($method !== 'POST') {
    jsonResponse(array('error' => 'Method not allowed'), 405);
}

$input = json_decode(file_get_contents('php://input'), true);
if (!is_array($input)) $input = $_POST;
if (!$input || empty($input['action'])) {
    jsonResponse(array('error' => 'Invalid request'), 400);
}

$csrf = isset($input['csrf_token']) ? $input['csrf_token'] : '';
if (!verifyCsrfToken($csrf)) {
    jsonResponse(array('error' => 'Invalid CSRF token'), 403);
}

$action = $input['action'];
$todoId = isset($input['todo_id']) ? $input['todo_id'] : '';
$todo = $todoId ? getTodoById($todoId) : null;

if ($action === 'create') {
    $title = trim(isset($input['title']) ? $input['title'] : '');
    if (!$title) jsonResponse(array('error' => 'Görev başlığı gerekli'), 400);

    $assignedTo = isset($input['assigned_to']) ? $input['assigned_to'] : '';
    if ($assignedTo && !getUserById($assignedTo)) $assignedTo = $userId;
    $parentId = isset($input['parent_id']) ? $input['parent_id'] : '';
    if ($parentId && !getTodoById($parentId)) $parentId = '';

    $created = createTodo(
        $userId,
        $title,
        isset($input['description']) ? trim($input['description']) : '',
        $assignedTo,
        isset($input['due_date']) ? $input['due_date'] : '',
        isset($input['priority']) ? $input['priority'] : 'NORMAL',
        $parentId
    );
    jsonResponse($created);
}

if (!$todo) jsonResponse(array('error' => 'Görev bulunamadı'), 404);

$isAdmin = isAdmin($currentUser);
$canEdit = $isAdmin || $todo['creator_id'] === $userId || $todo['assigned_to'] === $userId;

// Only creator, assignee or admin can act on a task (including claim)
if (!$canEdit) jsonResponse(array('error' => 'Bu görev için yetkiniz yok'), 403);

if ($action === 'claim') {
    if (in_array($todo['status'], array('DONE', 'CANCELLED'), true)) {
        jsonResponse(array('error' => 'Kapatılmış görev devralınamaz'), 400);
    }
    jsonResponse(updateTodo($todoId, array('assigned_to' => $userId)));
}

if ($action === 'update') {
    $data = array();
    foreach (array('title', 'description', 'assigned_to', 'due_date', 'priority', 'parent_id', 'status') as $field) {
        if (isset($input[$field])) $data[$field] = $input[$field];
    }
    if (isset($data['status']) && !in_array($data['status'], array('TODO', 'IN_PROGRESS', 'DONE', 'CANCELLED'), true)) {
        jsonResponse(array('error' => 'Geçersiz durum'), 400);
    }
    if (isset($data['assigned_to']) && $data['assigned_to'] && !getUserById($data['assigned_to'])) {
        unset($data['assigned_to']);
    }
    jsonResponse(updateTodo($todoId, $data));
}

if ($action === 'cancel') {
    if (in_array($todo['status'], array('DONE', 'CANCELLED'), true)) {
        jsonResponse(array('error' => 'Bu görev zaten kapatılmış'), 400);
    }
    $reason = trim(isset($input['reason']) ? (string)$input['reason'] : '');
    if (function_exists('mb_substr')) $reason = mb_substr($reason, 0, 500, 'UTF-8');
    else $reason = substr($reason, 0, 500);

    $note = date('Y-m-d H:i:s') . ' — ' . $currentUser['name'] . ': Görev yapılmadan kapatıldı';
    if ($reason !== '') $note .= ' — Neden: ' . $reason;

    $description = isset($todo['description']) ? trim($todo['description']) : '';
    if ($description !== '') $description .= "\n\n";
    $description .= $note;

    jsonResponse(updateTodo($todoId, array('status' => 'CANCELLED', 'description' => $description)));
}

if ($action === 'reopen') {
    if ($todo['status'] !== 'CANCELLED') {
        jsonResponse(array('error' => 'Sadece iptal edilmiş görev yeniden açılabilir'), 400);
    }
    jsonResponse(updateTodo($todoId, array('status' => 'TODO')));
}

if ($action === 'delete') {
    if (!$isAdmin && $todo['creator_id'] !== $userId) {
        jsonResponse(array('error' => 'Bu görevi silme yetkiniz yok'), 403);
    }
    deleteTodo($todoId);
    jsonResponse(array('success' => true));
}

jsonResponse(array('error' => 'Geçersiz işlem'), 400);
