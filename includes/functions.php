<?php
/**
 * Utility functions for dailyTakip
 * PHP 5.3 compatible
 */

function escapeHtml($string) {
    return htmlspecialchars($string, ENT_QUOTES, 'UTF-8');
}

function jsonResponse($data, $status = 200) {
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    echo unicodeJsonEncode($data);
    exit;
}

function generateCsrfToken() {
    if (!isset($_SESSION['csrf_token'])) {
        $_SESSION['csrf_token'] = bin2hex(openssl_random_pseudo_bytes(32));
    }
    return $_SESSION['csrf_token'];
}

function verifyCsrfToken($token) {
    if (!isset($_SESSION['csrf_token'])) return false;
    return hash_equals($_SESSION['csrf_token'], $token);
}

// PHP 5.3 compatible hash_equals
if (!function_exists('hash_equals')) {
    function hash_equals($a, $b) {
        if (strlen($a) !== strlen($b)) return false;
        $result = 0;
        for ($i = 0; $i < strlen($a); $i++) {
            $result |= ord($a[$i]) ^ ord($b[$i]);
        }
        return $result === 0;
    }
}

function sanitizeInput($input) {
    if (is_array($input)) {
        return array_map('sanitizeInput', $input);
    }
    return trim(strip_tags($input));
}

function formatDateShort($date) {
    if (empty($date)) return '';
    if (is_string($date)) $d = new DateTime($date);
    elseif ($date instanceof DateTime) $d = $date;
    else return '';
    $months = array('', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık');
    return $d->format('d') . ' ' . $months[(int)$d->format('n')] . ' ' . $d->format('Y');
}

function formatDateOnly($date) {
    if (empty($date)) return '';
    $d = is_string($date) ? new DateTime($date) : $date;
    return $d->format('Y-m-d');
}

function formatDateTime($date) {
    if (empty($date)) return '';
    if ($date instanceof DateTime) $d = $date;
    elseif (is_string($date)) $d = new DateTime($date);
    else return '';
    return $d->format('d.m.Y H:i');
}

function formatDateOnlyInput($date) {
    if (empty($date)) return date('Y-m-d');
    $d = is_string($date) ? new DateTime($date) : $date;
    return $d->format('Y-m-d');
}

function getWeekdayShort($date) {
    $days = array(1 => 'Pzt', 2 => 'Sal', 3 => 'Çar', 4 => 'Per', 5 => 'Cum', 6 => 'Cts', 7 => 'Paz');
    if (empty($date)) return '';
    $d = is_string($date) ? new DateTime($date) : $date;
    $n = (int)$d->format('N');
    return isset($days[$n]) ? $days[$n] : '';
}

function getWeekRange($date = null) {
    if (!$date) $date = new DateTime();
    elseif (is_string($date)) $date = new DateTime($date);

    $start = clone $date;
    $start->modify('this week')->setTime(0, 0, 0);

    $end = clone $start;
    $end->modify('+6 days')->setTime(23, 59, 59);

    return array(
        'start' => $start,
        'end' => $end
    );
}

function getMonthRange($date = null) {
    if (!$date) $date = new DateTime();
    elseif (is_string($date)) $date = new DateTime($date);

    $start = clone $date;
    $start->modify('first day of this month')->setTime(0, 0, 0);

    $end = clone $start;
    $end->modify('last day of this month')->setTime(23, 59, 59);

    return array(
        'start' => $start,
        'end' => $end
    );
}

function getDaysInMonth($year, $month) {
    return (int)date('t', mktime(0, 0, 0, $month, 1, $year));
}

function getFirstDayOfMonth($year, $month) {
    $day = date('w', mktime(0, 0, 0, $month, 1, $year));
    return $day === 0 ? 6 : $day - 1; // Convert Sunday=0 to Monday=0
}

function getStatusLabel($type) {
    $labels = array(
        STATUS_OFFICE => 'Ofiste',
        STATUS_REMOTE => 'Remote',
        STATUS_LEAVE => 'İzinli',
        STATUS_SICK => 'Hasta'
    );
    return isset($labels[$type]) ? $labels[$type] : $type;
}

function getStatusEmoji($type) {
    $emojis = array(
        STATUS_OFFICE => '🏢',
        STATUS_REMOTE => '🏠',
        STATUS_LEAVE => '🌴',
        STATUS_SICK => '🤒'
    );
    return isset($emojis[$type]) ? $emojis[$type] : '';
}

function getStatusBadge($type, $small = false) {
    if (empty($type)) return '<span class="text-xs text-muted-foreground">Belirtilmemiş</span>';

    $sizeClass = $small ? 'text-xs px-2 py-0.5' : 'text-sm px-2.5 py-1';
    $colorClass = getStatusColorClass($type);
    $emoji = getStatusEmoji($type);
    $label = getStatusLabel($type);

    return '<span class="inline-flex items-center gap-1 ' . $sizeClass . ' rounded-full font-medium border ' . $colorClass . '">' . $emoji . ' ' . $label . '</span>';
}

function getStatusColorClass($type) {
    $classes = array(
        STATUS_OFFICE => 'border-emerald-200 bg-emerald-50 text-emerald-700 dark:border-emerald-800 dark:bg-emerald-900/20 dark:text-emerald-400',
        STATUS_REMOTE => 'border-blue-200 bg-blue-50 text-blue-700 dark:border-blue-800 dark:bg-blue-900/20 dark:text-blue-400',
        STATUS_LEAVE => 'border-amber-200 bg-amber-50 text-amber-700 dark:border-amber-800 dark:bg-amber-900/20 dark:text-amber-400',
        STATUS_SICK => 'border-red-200 bg-red-50 text-red-700 dark:border-red-800 dark:bg-red-900/20 dark:text-red-400'
    );
    return isset($classes[$type]) ? $classes[$type] : 'border-slate-200 bg-slate-50 text-slate-700 dark:border-slate-700 dark:bg-slate-800 dark:text-slate-400';
}

function getLeaveTypeLabels() {
    return array(
        'ANNUAL' => 'Yıllık izin',
        'HOURLY' => 'Saatlik izin',
        'EXCUSE' => 'Mazeret',
        'SICK_REPORT' => 'Raporlu',
        'OTHER' => 'Diğer'
    );
}

function getLeaveTypeLabel($type) {
    $labels = getLeaveTypeLabels();
    return isset($labels[$type]) ? $labels[$type] : $type;
}

function getDailyStatusDisplay($row) {
    $type = is_array($row) ? (isset($row['type']) ? $row['type'] : '') : (string)$row;
    $secondary = (is_array($row) && !empty($row['secondary_type'])) ? $row['secondary_type'] : '';
    $leaveType = (is_array($row) && !empty($row['leave_type'])) ? $row['leave_type'] : '';
    $label = getStatusLabel($type);
    $emoji = getStatusEmoji($type);
    if ($secondary !== '') {
        $label .= ' + ' . getStatusLabel($secondary);
        $emoji .= getStatusEmoji($secondary);
    }
    if ($leaveType !== '' && ($type === 'LEAVE' || $secondary === 'LEAVE')) {
        $label .= ' (' . getLeaveTypeLabel($leaveType) . ')';
    }
    return array('type' => $type, 'secondary_type' => $secondary, 'leave_type' => $leaveType, 'label' => $label, 'emoji' => $emoji);
}

function getRoleLabel($role) {
    $labels = array(
        'ADMIN' => 'Admin',
        'SUPER_ADMIN' => 'Süper Admin',
        'PROJECT_MANAGER' => 'Proje Yöneticisi',
        'COORDINATOR' => 'Koordinatör',
        'VIEWER' => 'Salt Okunur',
        'MEMBER' => 'Üye'
    );
    return isset($labels[$role]) ? $labels[$role] : 'Üye';
}

function getUserAvatar($name, $size = 'w-8 h-8') {
    $initial = '';
    if (function_exists('mb_substr')) {
        $initial = mb_substr($name, 0, 1, 'UTF-8');
    }
    if ($initial === '') {
        $initial = substr($name, 0, 1);
    }
    if ($initial === '') $initial = '?';
    $colors = array('bg-blue-600', 'bg-emerald-600', 'bg-amber-600', 'bg-red-600', 'bg-purple-600', 'bg-pink-600', 'bg-indigo-600', 'bg-teal-600');
    $colorIndex = abs(crc32($name)) % count($colors);
    $color = $colors[$colorIndex];

    return '<div class="' . $size . ' rounded-full ' . $color . ' flex items-center justify-center text-white text-xs font-bold flex-shrink-0">' . escapeHtml(strtoupper($initial)) . '</div>';
}

function flash($type, $message) {
    $_SESSION['flash'] = array('type' => $type, 'message' => $message);
}

function getFlash() {
    if (isset($_SESSION['flash'])) {
        $flash = $_SESSION['flash'];
        unset($_SESSION['flash']);
        return $flash;
    }
    return null;
}

function formatFileSize($bytes) {
    if ($bytes < 1024) return $bytes . ' B';
    if ($bytes < 1024 * 1024) return round($bytes / 1024, 1) . ' KB';
    return round($bytes / (1024 * 1024), 1) . ' MB';
}

function getUploadedFilesHtml($filesJson) {
    if (empty($filesJson) || $filesJson === '[]') return '';

    $files = json_decode($filesJson, true);
    if (!is_array($files) || empty($files)) return '';

    $html = '<div class="mt-2 space-y-1">';
    foreach ($files as $f) {
        $name = escapeHtml($f['name']);
        $url = escapeHtml($f['url']);
        $size = isset($f['size']) ? formatFileSize($f['size']) : '';

        $html .= '<a href="' . $url . '" target="_blank" rel="noopener noreferrer" class="inline-flex items-center gap-1 text-xs text-blue-600 hover:underline mr-3">';
        $html .= '📎 ' . $name;
        if ($size) $html .= ' <span class="text-muted-foreground">(' . $size . ')</span>';
        $html .= '</a>';
    }
    $html .= '</div>';
    return $html;
}

function getTagsHtml($tags) {
    if (empty($tags)) return '';

    $tagArray = array_filter(array_map('trim', explode(',', $tags)));
    if (empty($tagArray)) return '';

    $html = '<div class="flex gap-1 mt-2">';
    foreach ($tagArray as $tag) {
        $tag = escapeHtml($tag);
        $html .= '<span class="text-xs px-2 py-0.5 rounded-full bg-blue-100 text-blue-700 dark:bg-blue-900/30 dark:text-blue-400">' . $tag . '</span>';
    }
    $html .= '</div>';
    return $html;
}

function getJiraLinkHtml($jiraLink) {
    if (empty($jiraLink)) return '';

    $jiraBase = 'https://jira.gelirler.gov.tr/browse/';
    $links = preg_split('/[\r\n,]+/', $jiraLink, -1, PREG_SPLIT_NO_EMPTY);
    $html = '<div class="mt-2 space-y-1">';
    foreach ($links as $link) {
        $link = trim($link);
        if (empty($link)) continue;
        $url = $link;
        // Jira issue key formatı (örn. EBLGANALIZ-3) girilmişse tam URL'ye tamamla
        if (preg_match('/^[A-Za-z0-9]+-[0-9]+$/', $link)) {
            $url = $jiraBase . $link;
        }
        $display = preg_replace('/^https?:\/\//', '', $url);
        $display = rtrim($display, '/');
        $html .= '<a href="' . escapeHtml($url) . '" target="_blank" rel="noopener noreferrer" class="flex items-center gap-1 text-xs text-blue-600 hover:underline">🔗 ' . escapeHtml($display) . '</a>';
    }
    $html .= '</div>';
    return $html;
}

function renderFlash() {
    $flash = getFlash();
    if (!$flash) return '';

    $alertClass = $flash['type'] === 'error' ? 'bg-red-50 text-red-700 border-red-200 dark:bg-red-900/20 dark:text-red-400 dark:border-red-800' : 'bg-emerald-50 text-emerald-700 border-emerald-200 dark:bg-emerald-900/20 dark:text-emerald-400 dark:border-emerald-800';

    return '<div class="mb-4 p-4 rounded-lg border ' . $alertClass . '" role="alert">' . escapeHtml($flash['message']) . '</div>';
}

/* ------------------------- Destek & Talep helpers ------------------------- */

function getSupportTypeLabels() {
    return array(
        'BUG' => 'Hata',
        'FEATURE' => 'Geliştirme',
        'IMPROVEMENT' => 'İyileştirme',
        'SUPPORT' => 'Destek'
    );
}

function getSupportStatusLabels() {
    return array(
        'NEW' => 'Yeni',
        'TRIAGED' => 'İnceleniyor',
        'PLANNED' => 'Planlandı',
        'IN_PROGRESS' => 'Geliştiriliyor',
        'IN_TEST' => 'Testte',
        'DONE' => 'Tamamlandı',
        'REJECTED' => 'Reddedildi'
    );
}

function getSupportPriorityLabels() {
    return array(
        'LOW' => 'Düşük',
        'NORMAL' => 'Normal',
        'HIGH' => 'Yüksek',
        'CRITICAL' => 'Kritik'
    );
}

function getSupportEnvironmentLabels() {
    return array(
        'TEST' => 'Test',
        'PROD' => 'Prod',
        'LOCAL' => 'Yerel'
    );
}

function getSupportTypeLabel($type) {
    $labels = getSupportTypeLabels();
    return isset($labels[$type]) ? $labels[$type] : $type;
}

function getSupportStatusLabel($status) {
    $labels = getSupportStatusLabels();
    return isset($labels[$status]) ? $labels[$status] : $status;
}

function getSupportPriorityLabel($priority) {
    $labels = getSupportPriorityLabels();
    return isset($labels[$priority]) ? $labels[$priority] : $priority;
}

function getSupportEnvironmentLabel($environment) {
    $labels = getSupportEnvironmentLabels();
    return isset($labels[$environment]) ? $labels[$environment] : $environment;
}

function getSupportTypeBadgeClass($type) {
    $classes = array(
        'BUG' => 'bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-300',
        'FEATURE' => 'bg-purple-100 text-purple-700 dark:bg-purple-900/30 dark:text-purple-300',
        'IMPROVEMENT' => 'bg-blue-100 text-blue-700 dark:bg-blue-900/30 dark:text-blue-300',
        'SUPPORT' => 'bg-teal-100 text-teal-700 dark:bg-teal-900/30 dark:text-teal-300'
    );
    return isset($classes[$type]) ? $classes[$type] : 'bg-slate-100 text-slate-700 dark:bg-slate-700 dark:text-slate-200';
}

function getSupportStatusBadgeClass($status) {
    $classes = array(
        'NEW' => 'bg-slate-100 text-slate-700 dark:bg-slate-700 dark:text-slate-200',
        'TRIAGED' => 'bg-amber-100 text-amber-800 dark:bg-amber-900/30 dark:text-amber-300',
        'PLANNED' => 'bg-indigo-100 text-indigo-700 dark:bg-indigo-900/30 dark:text-indigo-300',
        'IN_PROGRESS' => 'bg-blue-100 text-blue-700 dark:bg-blue-900/30 dark:text-blue-300',
        'IN_TEST' => 'bg-cyan-100 text-cyan-800 dark:bg-cyan-900/30 dark:text-cyan-300',
        'DONE' => 'bg-emerald-100 text-emerald-700 dark:bg-emerald-900/30 dark:text-emerald-300',
        'REJECTED' => 'bg-gray-200 text-gray-600 dark:bg-gray-700 dark:text-gray-300'
    );
    return isset($classes[$status]) ? $classes[$status] : 'bg-slate-100 text-slate-700 dark:bg-slate-700 dark:text-slate-200';
}

function getSupportPriorityBadgeClass($priority) {
    $classes = array(
        'LOW' => 'bg-slate-100 text-slate-600 dark:bg-slate-700 dark:text-slate-300',
        'NORMAL' => 'bg-blue-50 text-blue-700 dark:bg-blue-900/30 dark:text-blue-300',
        'HIGH' => 'bg-amber-100 text-amber-800 dark:bg-amber-900/30 dark:text-amber-300',
        'CRITICAL' => 'bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-300'
    );
    return isset($classes[$priority]) ? $classes[$priority] : 'bg-slate-100 text-slate-700 dark:bg-slate-700 dark:text-slate-200';
}

function isSupportClosedStatus($status) {
    return in_array($status, array('DONE', 'REJECTED'), true);
}

function canEditSupportRequest($request, $user) {
    if (!$request || !$user || empty($user['id'])) return false;
    if (isAdmin($user)) return true;
    if (isSupportClosedStatus(isset($request['status']) ? $request['status'] : '')) return false;

    $uid = $user['id'];
    if (isset($request['reporter_id']) && $request['reporter_id'] === $uid) return true;
    if (!empty($request['assignee_id']) && $request['assignee_id'] === $uid) return true;
    return false;
}

function canManageSupportRequest($request, $user) {
    if (!$request || !$user || empty($user['id'])) return false;
    if (isAdmin($user)) return true;
    return !empty($request['assignee_id']) && $request['assignee_id'] === $user['id'];
}

function canDeleteSupportRequest($request, $user) {
    return $request && $user && isAdmin($user);
}

function canDeleteSupportAttachment($attachment, $request, $user) {
    if (!$attachment || !$request || !$user || empty($user['id'])) return false;
    if (isAdmin($user)) return true;
    return !empty($attachment['uploaded_by']) && $attachment['uploaded_by'] === $user['id'];
}

function renderSupportReferenceLinks($value) {
    $value = trim((string)$value);
    if ($value === '') return '';

    $parts = preg_split('/[\r\n,]+/', $value, -1, PREG_SPLIT_NO_EMPTY);
    $html = '<div class="space-y-1">';
    $jiraBase = 'https://jira.gelirler.gov.tr/browse/';
    foreach ($parts as $item) {
        $item = trim($item);
        if ($item === '') continue;

        $url = '';
        if (preg_match('/^https?:\/\//i', $item)) {
            $url = $item;
        } elseif (preg_match('/^[A-Za-z][A-Za-z0-9]+-[0-9]+$/', $item)) {
            $url = $jiraBase . $item;
        }

        if ($url !== '') {
            $display = preg_replace('/^https?:\/\//', '', $url);
            $display = rtrim($display, '/');
            $html .= '<a href="' . escapeHtml($url) . '" target="_blank" rel="noopener noreferrer" class="inline-flex items-center gap-1 text-sm text-blue-600 dark:text-blue-400 hover:underline break-all">🔗 ' . escapeHtml($display) . '</a>';
        } else {
            $html .= '<span class="text-sm text-gray-700 dark:text-gray-300 break-all">' . escapeHtml($item) . '</span>';
        }
    }
    $html .= '</div>';
    return $html;
}

function buildSupportAiBrief($request, $attachments = array()) {
    if (!$request) return '';

    $type = isset($request['type']) ? $request['type'] : 'BUG';
    $title = isset($request['title']) ? $request['title'] : '';
    $module = isset($request['module']) ? trim($request['module']) : '';
    $id = isset($request['id']) ? $request['id'] : '';

    $lines = array();
    $lines[] = '# [' . $type . '] ' . $title;
    $lines[] = '';
    $lines[] = '- Talep No: ' . $id;
    $lines[] = '- Modül: ' . ($module !== '' ? $module : 'Belirtilmemiş');
    $lines[] = '- Ortam: ' . getSupportEnvironmentLabel(isset($request['environment']) ? $request['environment'] : 'TEST');
    $lines[] = '- Öncelik: ' . getSupportPriorityLabel(isset($request['priority']) ? $request['priority'] : 'NORMAL');
    $lines[] = '- Durum: ' . getSupportStatusLabel(isset($request['status']) ? $request['status'] : 'NEW');
    $lines[] = '- Bildiren: ' . (isset($request['reporter_name']) && $request['reporter_name'] !== '' ? $request['reporter_name'] : '-');
    $assigneeName = isset($request['assignee_name']) ? $request['assignee_name'] : '';
    $lines[] = '- Atanan: ' . ($assigneeName !== '' ? $assigneeName : 'Atanmadı');
    if (!empty($request['created_at'])) $lines[] = '- Oluşturma: ' . formatDateTime($request['created_at']);
    if (!empty($request['updated_at'])) $lines[] = '- Güncelleme: ' . formatDateTime($request['updated_at']);

    $sections = array(
        'Açıklama' => 'description',
        'Tekrar Adımları' => 'steps_to_reproduce',
        'Beklenen Sonuç' => 'expected_result',
        'Gerçekleşen Sonuç' => 'actual_result',
        'İş Kuralları / Kısıtlar' => 'business_rules',
        'Kabul Kriterleri' => 'acceptance_criteria',
        'İlgili Dosyalar' => 'related_files',
        'Referans Linki' => 'reference_link',
        'Çözüm Notu' => 'resolution_note'
    );

    $brief = implode("\n", $lines);
    foreach ($sections as $heading => $field) {
        $value = isset($request[$field]) ? trim((string)$request[$field]) : '';
        if ($value !== '') {
            $brief .= "\n\n## " . $heading . "\n" . $value;
        }
    }

    if (!empty($attachments)) {
        $brief .= "\n\n## Ekran Görüntüleri / Ekler";
        foreach ($attachments as $att) {
            $name = isset($att['file_name']) ? $att['file_name'] : '';
            if ($name === '') continue;
            $size = !empty($att['file_size']) ? ' (' . formatFileSize((int)$att['file_size']) . ')' : '';
            $brief .= "\n- " . $name . $size;
        }
    }

    return $brief . "\n";
}
