<?php
/**
 * Super Admin'e gecici yukseltme API
 *
 * POST action=elevate  -> super admin e-posta + sifre ile oturumu yukseltir
 * POST action=stop     -> yukseltmeyi yapan koordinator/PM hesabina doner
 *
 * Hem fetch (ajax=1 -> JSON) hem de normal form POST (redirect) desteklenir.
 */
require_once __DIR__ . '/../includes/config.php';

if (!isLoggedIn()) {
    if (isset($_POST['ajax']) && $_POST['ajax']) {
        jsonResponse(array('error' => 'Unauthorized'), 401);
    }
    header('Location: ' . APP_URL . 'login.php');
    exit;
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    if (isset($_GET['ajax']) && $_GET['ajax']) {
        jsonResponse(array('error' => 'Method not allowed'), 405);
    }
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

$isAjax = isset($_POST['ajax']) && $_POST['ajax'];

$csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
if (!verifyCsrfToken($csrf)) {
    if ($isAjax) jsonResponse(array('error' => 'Invalid CSRF token'), 403);
    header('Location: ' . APP_URL . 'pages/profile.php?elevate_err=csrf');
    exit;
}

$action = isset($_POST['action']) ? $_POST['action'] : '';

if ($action === 'stop') {
    stopSuperAdminElevation();
    if ($isAjax) jsonResponse(array('success' => true, 'redirect' => APP_URL . 'index.php'));
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

if ($action !== 'elevate') {
    if ($isAjax) jsonResponse(array('error' => 'Gecersiz istek'), 400);
    header('Location: ' . APP_URL . 'pages/profile.php');
    exit;
}

if (!canElevateToSuperAdmin()) {
    if ($isAjax) jsonResponse(array('error' => 'Bu islem icin yetkiniz yok'), 403);
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

$email = isset($_POST['superadmin_email']) ? trim($_POST['superadmin_email']) : '';
$password = isset($_POST['superadmin_password']) ? $_POST['superadmin_password'] : '';

if ($email === '' || $password === '') {
    if ($isAjax) jsonResponse(array('error' => 'E-posta ve sifre gerekli'), 400);
    header('Location: ' . APP_URL . 'pages/profile.php?elevate_err=empty');
    exit;
}

$result = elevateToSuperAdmin($email, $password);

if (isset($result['error'])) {
    if ($isAjax) jsonResponse(array('error' => $result['error']), 403);
    header('Location: ' . APP_URL . 'pages/profile.php?elevate_err=1');
    exit;
}

if ($isAjax) {
    jsonResponse(array('success' => true, 'redirect' => APP_URL . 'pages/admin/projects.php'));
}

header('Location: ' . APP_URL . 'pages/admin/projects.php');
exit;
