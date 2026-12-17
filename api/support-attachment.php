<?php
/**
 * Destek & Talep eki sunucu (yetkili kullanicilar)
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$attachmentId = isset($_GET['id']) ? $_GET['id'] : '';

if (!$attachmentId) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Ek bulunamadi';
    exit;
}

$attachment = getSupportAttachmentById($attachmentId);
if (!$attachment) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Ek bulunamadi';
    exit;
}

$dir = rtrim(UPLOAD_DIR, '/\\') . '/support';
$path = $dir . '/' . basename($attachment['file_path']);
if (!is_file($path)) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Dosya bulunamadi';
    exit;
}

$allowedMimes = array(
    'image/jpeg', 'image/png', 'image/gif', 'image/webp', 'application/pdf'
);
$mime = isset($attachment['mime_type']) ? $attachment['mime_type'] : '';
if (!in_array($mime, $allowedMimes, true)) {
    $mime = 'application/octet-stream';
}

$fileName = isset($attachment['file_name']) ? $attachment['file_name'] : 'ek';
$fileName = preg_replace('/[\r\n"]/', '_', $fileName);

header('Content-Type: ' . $mime);
header('X-Content-Type-Options: nosniff');
header('Content-Length: ' . filesize($path));
header('Content-Disposition: inline; filename="' . $fileName . '"; filename*=UTF-8\'\'' . rawurlencode($fileName));
header('Cache-Control: private, max-age=300');
readfile($path);
exit;
