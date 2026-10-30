<?php
/**
 * Missing Notes API - returns users who haven't added notes in date range
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

header('Content-Type: application/json; charset=utf-8');

requireLogin();

// Yalnizca yonetim goruntuleme yetkisi olanlar (ADMIN/KOORDINATOR/PM/SUPER_ADMIN/VIEWER)
// eksik not listesini gorebilir; duz uye goremez.
if (!canViewManagement()) {
    jsonResponse(array('error' => 'Yetkiniz yok'), 403);
}

$startDate = isset($_GET['startDate']) ? $_GET['startDate'] : date('Y-m-d');
$endDate = isset($_GET['endDate']) ? $_GET['endDate'] : date('Y-m-d');

$users = getAllUsers(true);
$notes = getDailyNotes(array('start_date' => $startDate, 'end_date' => $endDate));
$statuses = getDailyStatuses(array('start_date' => $startDate, 'end_date' => $endDate));

$userIdsWithNotes = array();
foreach ($notes as $n) {
    $userIdsWithNotes[] = $n['user_id'];
}

$userIdsOnLeave = array();
foreach ($statuses as $status) {
    if ($status['type'] === STATUS_LEAVE) {
        $userIdsOnLeave[] = $status['user_id'];
    }
}

$missingUsers = array_filter($users, function($u) use ($userIdsWithNotes, $userIdsOnLeave) {
    return !in_array($u['id'], $userIdsWithNotes) && !in_array($u['id'], $userIdsOnLeave);
});

jsonResponse(array_values($missingUsers));
