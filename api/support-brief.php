<?php
/**
 * Destek & Talep - AI Brief (Markdown indir)
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$requestId = isset($_GET['id']) ? $_GET['id'] : '';
if (!$requestId) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Talep bulunamadi';
    exit;
}

$request = getSupportRequestById($requestId);
if (!$request) {
    http_response_code(404);
    header('Content-Type: text/plain; charset=utf-8');
    echo 'Talep bulunamadi';
    exit;
}

$attachments = getSupportRequestAttachments($request['id']);
$markdown = buildSupportAiBrief($request, $attachments);

$safeId = preg_replace('/[^A-Za-z0-9_-]/', '', $request['id']);
header('Content-Type: text/markdown; charset=utf-8');
header('Content-Disposition: attachment; filename="destek-talebi-' . $safeId . '.md"');
header('Cache-Control: private, no-store');
echo $markdown;
exit;
