<?php
/**
 * Tatil senkronizasyonu API (Sybase -> PostgreSQL)
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/sybase_holidays.php';

$currentUser = requireLogin();
if (!isAdmin($currentUser)) {
    http_response_code(403);
    exit('Yetki yok');
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    header('Location: ' . APP_URL . 'pages/admin/holidays.php');
    exit;
}

$csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
if (!verifyCsrfToken($csrf)) {
    flash('error', 'Güvenlik hatası (CSRF)');
    header('Location: ' . APP_URL . 'pages/admin/holidays.php');
    exit;
}

$from = isset($_POST['from']) ? trim($_POST['from']) : date('Y-01-01');
$dryRun = !empty($_POST['dry_run']);
$projectId = isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : null;

$result = sync_holidays_from_sybase($from, $projectId, $dryRun);

$_SESSION['holiday_sync_result'] = $result;

if (!empty($result['ok'])) {
    $stats = isset($result['stats']) ? $result['stats'] : array();
    $msg = ($dryRun ? 'Önizleme tamamlandı' : 'Senkronizasyon tamamlandı')
        . ' (eklenen=' . (isset($stats['insert']) ? $stats['insert'] : 0)
        . ', güncellenen=' . (isset($stats['update']) ? $stats['update'] : 0)
        . ', atlanan=' . (isset($stats['skip']) ? $stats['skip'] : 0)
        . ', hata=' . (isset($stats['error']) ? $stats['error'] : 0) . ')';
    flash('success', $msg);
} else {
    flash('error', 'Senkronizasyon başarısız: ' . (isset($result['error']) ? $result['error'] : 'bilinmeyen hata'));
}

header('Location: ' . APP_URL . 'pages/admin/holidays.php');
exit;
