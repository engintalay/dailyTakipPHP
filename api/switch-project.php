<?php
/**
 * Switch active project API
 */
require_once __DIR__ . '/../includes/config.php';

if (!isLoggedIn()) {
    jsonResponse(array('error' => 'Unauthorized'), 401);
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    jsonResponse(array('error' => 'Method not allowed'), 405);
}

$csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
if (!verifyCsrfToken($csrf)) {
    jsonResponse(array('error' => 'Invalid CSRF token'), 403);
}

if (!function_exists('db_pdo_set_active_project')) {
    jsonResponse(array('error' => 'Coklu proje destegi PostgreSQL backend ile mumkun'), 400);
}

$projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
$userId = isset($_SESSION['user_id']) ? $_SESSION['user_id'] : null;
$isAjax = isset($_POST['ajax']) && $_POST['ajax'];

if ($projectId <= 0 || !$userId) {
    if ($isAjax) jsonResponse(array('error' => 'Gecersiz istek'), 400);
    header('Location: ' . APP_URL . 'index.php?proj_err=1');
    exit;
}

if (!db_pdo_set_active_project($userId, $projectId)) {
    if ($isAjax) jsonResponse(array('error' => 'Bu projeye erisim yetkiniz yok'), 403);
    header('Location: ' . APP_URL . 'index.php?proj_err=1');
    exit;
}

// Success: redirect for form posts, JSON for AJAX
if ($isAjax) {
    jsonResponse(array('success' => true, 'project_id' => $projectId));
}

header('Location: ' . APP_URL . 'index.php');
exit;
