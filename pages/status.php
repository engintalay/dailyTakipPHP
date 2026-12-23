<?php
/**
 * Status tracking page
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isAdmin($currentUser);
$effectiveUserId = getEffectiveUserId();

// Get users for admin
$users = $isAdmin ? getAllUsers(true) : array();

// Filters
$targetUserId = isset($_GET['userId']) ? $_GET['userId'] : '';
$selectedDate = isset($_GET['date']) ? $_GET['date'] : date('Y-m-d');
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $selectedDate)) $selectedDate = date('Y-m-d');

// Get current user's status for selected date
$status = getDailyStatusByUserAndDate($effectiveUserId, $selectedDate);

// Check for missing status warnings
$allMissingStatus = getUsersWithMissingStatus();
$missingStatusUsers = $isAdmin ? $allMissingStatus : array();
$personalMissingDates = array();
if (!$isAdmin) {
    foreach ($allMissingStatus as $mu) {
        if (isset($mu['user']['id']) && $mu['user']['id'] === $effectiveUserId) {
            $personalMissingDates = $mu['missing_dates'];
            break;
        }
    }
}
$todayStatus = getDailyStatusByUserAndDate($effectiveUserId, date('Y-m-d'));
$missingToday = ($todayStatus === null);

// Get month statuses for calendar
$currentMonth = isset($_GET['month']) ? $_GET['month'] : substr($selectedDate, 0, 7);
if (!preg_match('/^\d{4}-\d{2}$/', $currentMonth)) $currentMonth = date('Y-m');
list($year, $month) = explode('-', $currentMonth);
$monthNames = array('', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık');
$monthLabel = $monthNames[(int)$month] . ' ' . $year;
$daysInMonth = (int)date('t', mktime(0, 0, 0, $month, 1, $year));
$firstDay = (int)date('w', mktime(0, 0, 0, $month, 1, $year));
$firstDay = $firstDay === 0 ? 6 : $firstDay - 1; // Mon=0

$monthStart = sprintf('%s-%02d-01', $year, $month);
$monthEnd = sprintf('%s-%02d-%02d', $year, $month, $daysInMonth);

$monthStatuses = getDailyStatuses(array(
    'user_id' => $effectiveUserId,
    'start_date' => $monthStart,
    'end_date' => $monthEnd
));

$statusRowMap = array();
$statusMap = array();
foreach ($monthStatuses as $s) {
    $statusRowMap[$s['date']] = $s;
    $statusMap[$s['date']] = $s['type'];
}
if ($status && !isset($statusRowMap[$selectedDate])) {
    $statusRowMap[$selectedDate] = $status;
    $statusMap[$selectedDate] = $status['type'];
}
$statusJsData = array();
foreach ($statusRowMap as $dateKey => $row) {
    $statusJsData[$dateKey] = array(
        'type' => $row['type'],
        'secondary_type' => isset($row['secondary_type']) ? $row['secondary_type'] : '',
        'leave_type' => isset($row['leave_type']) ? $row['leave_type'] : '',
        'note' => isset($row['note']) ? $row['note'] : '',
    );
}

// Takvim boyamasi icin: hafta sonu + resmi tatiller (tam gun / yarim gun)
$holidayMap = array();
foreach (getHolidays() as $h) {
    $holidayMap[$h['date']] = $h;
}

// Handle form submissions
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action'])) {
    $csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
    if (verifyCsrfToken($csrf)) {
        if ($_POST['action'] === 'set_status') {
            $type = isset($_POST['type']) ? $_POST['type'] : '';
            if ($type === '' && !empty($_POST['delete_if_empty'])) {
                $date = isset($_POST['date']) ? $_POST['date'] : $selectedDate;
                $userId = $isAdmin && !empty($_POST['user_id']) ? $_POST['user_id'] : $effectiveUserId;
                deleteDailyStatus($userId, $date);
                flash('success', 'Durum silindi');
                header('Location: ' . APP_URL . 'pages/status.php?date=' . $date . ($isAdmin && $userId ? '&userId=' . $userId : ''));
                exit;
            }
            $note = isset($_POST['note']) ? $_POST['note'] : '';
            $date = isset($_POST['date']) ? $_POST['date'] : $selectedDate;
            $userId = $isAdmin && !empty($_POST['user_id']) ? $_POST['user_id'] : $effectiveUserId;
            $allowNonWorkday = !empty($_POST['allow_non_workday']);
            $secondaryType = isset($_POST['secondary_type']) ? $_POST['secondary_type'] : '';
            $leaveType = isset($_POST['leave_type']) ? $_POST['leave_type'] : '';
            $options = array(
                'allow_non_workday' => $allowNonWorkday,
                'secondary_type' => $secondaryType,
                'leave_type' => $leaveType,
            );

            if (!empty($_POST['range_end'])) {
                $result = setDailyStatusRange($userId, $date, $_POST['range_end'], $type, $note, $options);
            } else {
                $result = setDailyStatus($userId, $date, $type, $note, $options);
            }

            if (isset($result['error'])) {
                flash('error', $result['error']);
            } elseif (is_array($result) && isset($result['skipped_non_workdays']) && !empty($result['skipped_non_workdays'])) {
                $skipped = $result['skipped_non_workdays'];
                $sample = array_slice($skipped, 0, 5);
                $msg = 'Durum güncellendi. Hafta sonu/tatil olduğu için atlanan günler: ' . implode(', ', $sample);
                if (count($skipped) > 5) $msg .= ' (+' . (count($skipped) - 5) . ' gün)';
                flash('success', $msg);
            } else {
                flash('success', 'Durum güncellendi');
            }
            header('Location: ' . APP_URL . 'pages/status.php?date=' . $date . ($isAdmin && $userId ? '&userId=' . $userId : ''));
            exit;
        } elseif ($_POST['action'] === 'delete_status') {
            $date = $_POST['date'];
            $userId = $isAdmin && !empty($_POST['user_id']) ? $_POST['user_id'] : $effectiveUserId;
            deleteDailyStatus($userId, $date);
            flash('success', 'Durum silindi');
            header('Location: ' . APP_URL . 'pages/status.php?date=' . $date);
            exit;
        }
    }
}

$pageTitle = 'Durum Takibi';
$currentPath = 'pages/status.php';
?>
<?php include __DIR__ . '/../includes/header.php'; ?>

<div class="space-y-6">
    <h1 class="text-2xl font-bold">Durum Takibi</h1>

    <?php if ($isAdmin && !empty($missingStatusUsers)): ?>
    <div class="bg-amber-50 text-amber-800 border border-amber-200 dark:bg-amber-950/30 dark:text-amber-300 dark:border-amber-800 rounded-lg p-3">
        <h3 class="text-sm font-semibold mb-2">⚠️ Eksik Durum Uyarısı</h3>
        <p class="text-xs mb-2">Aşağıdaki kullanıcılar için mevcut ve gelecek hafta (Pzt-Cum) için durum girilmemiş. Tarihe tıklayarak doğrudan durum girebilirsiniz:</p>
        <ul class="text-xs space-y-1.5">
            <?php foreach ($missingStatusUsers as $mu):
                $muId = $mu['user']['id'];
                $muName = $mu['user']['name'];
            ?>
            <li class="flex flex-wrap items-center gap-1.5">
                <span class="font-medium"><?php echo escapeHtml($muName); ?>:</span>
                <?php foreach ($mu['missing_dates'] as $d): ?>
                <a href="<?php echo escapeHtml(APP_URL . 'pages/status.php?userId=' . $muId . '&date=' . $d . '&month=' . substr($d, 0, 7)); ?>#statusForm"
                   title="<?php echo escapeHtml($muName . ' — ' . formatDateShort($d) . ' durumu gir'); ?>"
                   class="inline-flex items-center gap-1 px-1.5 py-0.5 rounded bg-amber-100 dark:bg-amber-900/40 border border-amber-300 dark:border-amber-700 font-medium hover:bg-amber-200 dark:hover:bg-amber-800/60">
                    + <?php echo date('d.m', strtotime($d)); ?>
                </a>
                <?php endforeach; ?>
            </li>
            <?php endforeach; ?>
        </ul>
    </div>
    <?php endif; ?>

    <?php if (!$isAdmin && !empty($personalMissingDates)): ?>
    <div class="bg-amber-50 text-amber-800 border border-amber-200 dark:bg-amber-950/30 dark:text-amber-300 dark:border-amber-800 rounded-lg p-3">
        <h3 class="text-sm font-semibold mb-2">⚠️ Eksik Durum Uyarısı</h3>
        <p class="text-xs mb-2">Mevcut ve gelecek hafta (Pzt-Cum) için durum girmediğiniz günler. Tarihe tıklayarak doğrudan durum girebilirsiniz:</p>
        <div class="flex flex-wrap gap-1.5 text-xs">
            <?php foreach ($personalMissingDates as $d): ?>
            <a href="<?php echo escapeHtml(APP_URL . 'pages/status.php?date=' . $d . '&month=' . substr($d, 0, 7)); ?>#statusForm"
               title="<?php echo escapeHtml(formatDateShort($d) . ' durumu gir'); ?>"
               class="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-amber-100 dark:bg-amber-900/40 border border-amber-300 dark:border-amber-700 font-medium hover:bg-amber-200 dark:hover:bg-amber-800/60">
                + <?php echo date('d.m', strtotime($d)); ?>
            </a>
            <?php endforeach; ?>
        </div>
    </div>
    <?php endif; ?>

    <?php if ($missingToday): ?>
    <div class="bg-red-50 text-red-800 border border-red-200 dark:bg-red-950/30 dark:text-red-300 dark:border-red-800 rounded-lg p-3">
        <p class="text-sm font-medium">⚠️ <strong><?php echo escapeHtml($currentUser['name']); ?></strong>, bugünün durumunu girmediniz!</p>
        <p class="text-xs mt-1 opacity-90">Lütfen durumunuzu girmeyi unutmayın.</p>
    </div>
    <?php endif; ?>

    <?php if ($isAdmin): ?>
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-2">
        <label class="block text-xs font-medium mb-1">Kullanıcı</label>
        <form method="GET" class="flex items-end gap-2">
            <select name="userId" onchange="this.form.submit()" class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                <option value="">Kendim (<?php echo escapeHtml($currentUser['name']); ?>)</option>
                <?php foreach ($users as $u): if ($u['id'] === $currentUser['id']) continue; ?>
                <option value="<?php echo $u['id']; ?>" <?php echo $targetUserId === $u['id'] ? 'selected' : ''; ?>><?php echo escapeHtml($u['name']); ?></option>
                <?php endforeach; ?>
            </select>
            <input type="hidden" name="date" value="<?php echo escapeHtml($selectedDate); ?>">
        </form>
    </div>
    <?php endif; ?>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-3">
        <div class="flex items-center justify-between mb-2">
            <h2 class="text-xs font-semibold">Durum Girişi — <?php
                $filtered = array_filter($users, function($u) use ($targetUserId) { return $u['id'] === $targetUserId; });
                $filtered = array_values($filtered);
                $label = $targetUserId ? (isset($filtered[0]) ? $filtered[0]['name'] : '') : $currentUser['name'];
if (empty($label) && !$targetUserId) $label = $currentUser['name'];
                echo escapeHtml($label);
            ?></h2>
            <label class="flex items-center gap-1 text-xs text-gray-500 cursor-pointer">
                <input type="checkbox" id="rangeMode" class="rounded" <?php echo isset($_GET['range']) ? 'checked' : ''; ?>> Aralık
            </label>
        </div>

        <form method="POST" id="statusForm">
            <input type="hidden" name="action" value="set_status">
            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
            <?php if ($isAdmin && $targetUserId): ?><input type="hidden" name="user_id" value="<?php echo escapeHtml($targetUserId); ?>"><?php endif; ?>

            <div class="grid grid-cols-1 sm:grid-cols-2 gap-2 mb-2">
                <div>
                    <label class="block text-xs text-gray-500 mb-0.5">Tarih</label>
                    <input type="date" name="date" value="<?php echo escapeHtml($selectedDate); ?>" id="selectedDate"
                           class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700"
                           max="<?php echo isset($_GET['range']) ? (isset($_GET['range_end']) ? $_GET['range_end'] : $selectedDate) : ''; ?>">
                </div>
                <div id="rangeEndDiv" class="hidden">
                    <label class="block text-xs text-gray-500 mb-0.5">Bitiş</label>
                    <input type="date" name="range_end" id="rangeEnd" value="<?php echo isset($_GET['range_end']) ? escapeHtml($_GET['range_end']) : $selectedDate; ?>"
                           min="<?php echo $selectedDate; ?>"
                           class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                </div>
            </div>

            <?php
            $statusHere = isset($statusMap[$selectedDate]) ? $statusMap[$selectedDate] : null;
            $statusHereRow = isset($statusRowMap[$selectedDate]) ? $statusRowMap[$selectedDate] : $status;
            $statusDisplay = getDailyStatusDisplay($statusHereRow ? $statusHereRow : '');
            if ($statusHere && $selectedDate !== date('Y-m-d')): ?>
            <div class="mb-2 text-xs text-gray-500">
                Mevcut: <span class="font-medium px-1.5 py-0.5 rounded-full <?php echo getStatusColorClass($statusHere); ?>">
                    <?php echo escapeHtml($statusDisplay['emoji']); ?> <?php echo escapeHtml($statusDisplay['label']); ?>
                </span>
            </div>
            <?php endif; ?>

            <div class="grid grid-cols-2 sm:grid-cols-4 gap-2">
                <?php
                $options = array(
                    STATUS_OFFICE => array('label' => '🏢 Ofiste', 'color' => 'border-emerald-500 bg-emerald-50 dark:bg-emerald-950/20'),
                    STATUS_REMOTE => array('label' => '🏠 Remote', 'color' => 'border-blue-500 bg-blue-50 dark:bg-blue-950/20'),
                    STATUS_LEAVE  => array('label' => '🌴 İzinli', 'color' => 'border-amber-500 bg-amber-50 dark:bg-amber-950/20'),
                    STATUS_SICK   => array('label' => '🤒 Hasta', 'color' => 'border-red-500 bg-red-50 dark:bg-red-950/20'),
                    ''            => array('label' => '❌ Boş', 'color' => 'border-gray-300 dark:border-gray-700'),
                );
                foreach ($options as $type => $opt):
                    $active = ($statusHere === $type) ? 'border-2 scale-105 shadow-md' : 'border-gray-300 dark:border-gray-600 hover:border-gray-400';
                ?>
                <button type="button" onclick="setStatus('<?php echo $type; ?>')"
                        oncontextmenu="return openStatusContextMenu(event, '<?php echo $type; ?>', document.getElementById('selectedDate').value, true)"
                        class="p-2 rounded-lg border-2 text-center transition-all <?php echo $opt['color'] . ' ' . $active; ?>">
                    <div class="text-xs"><?php echo $opt['label']; ?></div>
                </button>
                <?php endforeach; ?>
            </div>

            <div class="mt-2">
                <label class="block text-xs text-gray-500 mb-0.5">Not</label>
                <input type="text" name="note" id="statusNote"
                       value="<?php echo $status ? escapeHtml($status['note']) : ''; ?>"
                       class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700"
                       placeholder="Not ekle...">
            </div>

            <p class="mt-2 text-[11px] text-gray-400">İpucu: Hücrelere veya durum butonlarına sağ tıklayarak 2. giriş ve izin türü ekleyebilirsiniz.</p>

            <label class="mt-2 inline-flex items-start gap-2 text-xs text-gray-600 dark:text-gray-300 cursor-pointer">
                <input type="checkbox" name="allow_non_workday" id="allowNonWorkday" value="1" class="mt-0.5 rounded border-gray-300 dark:border-gray-600">
                <span>
                    Hafta sonu / resmi tatile izin ver
                    <span class="block text-[11px] text-gray-400 mt-0.5">Varsayılan kapalı. Sadece gerekliyse işaretleyin.</span>
                </span>
            </label>

            <div id="rangeDisplay" class="hidden mt-1 text-xs text-gray-500"></div>
        </form>
    </div>

    <!-- Calendar -->
    <div id="statusContextMenu" class="hidden fixed z-50 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg shadow-xl p-3 text-xs w-[240px]">
        <div id="statusContextTitle" class="font-semibold text-gray-700 dark:text-gray-200 mb-2">Durum seçenekleri</div>
        <div id="statusContextBody" class="space-y-1"></div>
    </div>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-3">
        <div class="flex items-center justify-between mb-1">
            <h2 class="text-xs font-semibold">Takvim — <?php echo escapeHtml($label); ?></h2>
            <div class="flex gap-1">
                <button onclick="window.location.href='<?php echo APP_URL; ?>pages/status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' -1 month')); ?><?php echo $targetUserId ? '&userId=' . $targetUserId : ''; ?>'" class="px-2 py-0.5 text-[11px] border border-gray-300 dark:border-gray-600 rounded hover:bg-gray-100 dark:hover:bg-gray-700">←</button>
                <span class="px-2 py-0.5 text-[11px] font-medium"><?php echo escapeHtml($monthLabel); ?></span>
                <button onclick="window.location.href='<?php echo APP_URL; ?>pages/status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' +1 month')); ?><?php echo $targetUserId ? '&userId=' . $targetUserId : ''; ?>'" class="px-2 py-0.5 text-[11px] border border-gray-300 dark:border-gray-600 rounded hover:bg-gray-100 dark:hover:bg-gray-700">→</button>
            </div>
        </div>

        <div class="grid grid-cols-7 gap-[1px]">
            <?php foreach (array('Pzt','Sal','Çar','Per','Cum','Cmt','Paz') as $d): ?>
            <div class="text-center text-[10px] font-medium text-gray-500 dark:text-gray-400 py-1"><?php echo $d; ?></div>
            <?php endforeach; ?>

            <?php for ($i = 0; $i < $firstDay; $i++): ?>
            <div></div>
            <?php endfor; ?>

            <?php for ($day = 1; $day <= $daysInMonth; $day++):
                $dateStr = sprintf('%s-%02d-%02d', $year, $month, $day);
                $isToday = $dateStr === date('Y-m-d');
                $isSelected = $dateStr === $selectedDate;
                $status = isset($statusMap[$dateStr]) ? $statusMap[$dateStr] : null;
                $cellRow = isset($statusRowMap[$dateStr]) ? $statusRowMap[$dateStr] : null;
                $cellDisplay = getDailyStatusDisplay($cellRow ? $cellRow : '');
                $dow = (int)date('w', mktime(0, 0, 0, $month, $day, $year));
                $isWeekend = ($dow === 0 || $dow === 6);
                $holiday = isset($holidayMap[$dateStr]) ? $holidayMap[$dateStr] : null;
                $isHalfDay = $holiday && !empty($holiday['is_half_day']);
                $holidayName = $holiday ? $holiday['name'] : '';

                // Boyama onceligi: tatil > hafta sonu > durum rengi
                if ($holiday) {
                    $paint = $isHalfDay
                        ? 'bg-orange-100 text-orange-800 border-orange-300 dark:bg-orange-900/40 dark:text-orange-300 dark:border-orange-700'
                        : 'bg-red-100 text-red-800 border-red-300 dark:bg-red-900/40 dark:text-red-300 dark:border-red-700';
                } elseif ($isWeekend) {
                    $paint = 'bg-gray-100 text-gray-500 border-gray-300 dark:bg-gray-700/50 dark:text-gray-400 dark:border-gray-600';
                } elseif ($status) {
                    $paint = getStatusColorClass($status);
                } else {
                    $paint = 'border-gray-300 dark:border-gray-600 text-gray-500 hover:bg-gray-100 dark:hover:bg-gray-700';
                }
            ?>
            <button type="button" onclick="setDateAndCycle('<?php echo $dateStr; ?>', '<?php echo escapeHtml($status ? $status : ''); ?>')"
                    oncontextmenu="return openStatusContextMenu(event, '<?php echo escapeHtml($status ? $status : ''); ?>', '<?php echo $dateStr; ?>')"
                    data-status="<?php echo escapeHtml($status ? $status : ''); ?>"
                    data-secondary="<?php echo escapeHtml($cellDisplay['secondary_type']); ?>"
                    data-leave-type="<?php echo escapeHtml($cellDisplay['leave_type']); ?>"
                    title="<?php echo escapeHtml(($holidayName !== '' ? $holidayName . ($isHalfDay ? ' (yarım gün)' : '') : ($isWeekend ? 'Hafta sonu' : '')) . ($status ? ' · ' . $cellDisplay['label'] : '')); ?>"
                    class="text-center text-[10px] border transition-all py-1 rounded-sm <?php
                        echo $paint;
                        if ($isSelected) echo ' ring-1 ring-blue-500 border-blue-500';
                        elseif ($isToday) echo ' ring-1 ring-blue-400';
                    ?>">
                <div class="font-medium leading-tight"><?php echo $day; ?></div>
                <?php if ($holiday && !$status): ?><div class="leading-tight"><?php echo $isHalfDay ? '🕐' : '🎉'; ?></div>
                <?php elseif ($status): ?><div class="leading-tight"><?php echo escapeHtml($cellDisplay['emoji']); ?></div><?php endif; ?>
            </button>
            <?php endfor; ?>
        </div>

        <div class="flex flex-wrap gap-x-4 gap-y-1 mt-2 text-[10px] text-gray-500 dark:text-gray-400">
            <span>🏢 Ofiste</span><span>🏠 Remote</span><span>🌴 İzinli</span><span>🤒 Hasta</span>
            <span class="text-red-600 dark:text-red-400">🎉 Resmi tatil</span>
            <span class="text-orange-600 dark:text-orange-400">🕐 Yarım gün</span>
            <span class="text-gray-500">Hafta sonu</span>
        </div>
    </div>
</div>

<script>
const STATUS_LABELS = {
    '': 'Boş',
    'OFFICE': '🏢 Ofiste',
    'REMOTE': '🏠 Remote',
    'LEAVE': '🌴 İzinli',
    'SICK': '🤒 Hasta'
};
const LEAVE_TYPE_LABELS = <?php echo json_encode(getLeaveTypeLabels(), JSON_UNESCAPED_UNICODE); ?>;
const STATUS_ROWS = <?php echo json_encode($statusJsData, JSON_UNESCAPED_UNICODE); ?>;
const CSRF_TOKEN = '<?php echo $csrfToken; ?>';
const FORM_USER_ID = '<?php echo $isAdmin && $targetUserId ? escapeHtml($targetUserId) : ''; ?>';

document.getElementById('rangeMode').addEventListener('change', function() {
    const endDiv = document.getElementById('rangeEndDiv');
    const display = document.getElementById('rangeDisplay');
    if (this.checked) {
        endDiv.classList.remove('hidden');
    } else {
        endDiv.classList.add('hidden');
        display.classList.add('hidden');
    }
});

function getStatusRow(dateStr) {
    return STATUS_ROWS[dateStr] || { type: '', secondary_type: '', leave_type: '', note: '' };
}

function makeHidden(name, value) {
    const input = document.createElement('input');
    input.type = 'hidden';
    input.name = name;
    input.value = value == null ? '' : value;
    return input;
}

function submitStatus(dateStr, type, secondaryType, leaveType, note, allowNonWorkday, deleteIfEmpty) {
    const form = document.createElement('form');
    form.method = 'POST';
    form.appendChild(makeHidden('action', 'set_status'));
    form.appendChild(makeHidden('csrf_token', CSRF_TOKEN));
    form.appendChild(makeHidden('date', dateStr));
    if (FORM_USER_ID) form.appendChild(makeHidden('user_id', FORM_USER_ID));
    form.appendChild(makeHidden('type', type || ''));
    form.appendChild(makeHidden('secondary_type', secondaryType || ''));
    form.appendChild(makeHidden('leave_type', leaveType || ''));
    form.appendChild(makeHidden('note', note || ''));
    if (allowNonWorkday) form.appendChild(makeHidden('allow_non_workday', '1'));
    if (deleteIfEmpty) form.appendChild(makeHidden('delete_if_empty', '1'));
    document.body.appendChild(form);
    form.submit();
}

function setStatus(type) {
    const dateStr = document.getElementById('selectedDate').value;
    const row = getStatusRow(dateStr);
    const noteEl = document.getElementById('statusNote');
    const note = (dateStr === '<?php echo $selectedDate; ?>' && noteEl) ? noteEl.value : row.note;
    const secondary = (type === '' || row.secondary_type === type) ? '' : row.secondary_type;
    const leave = (secondary === 'LEAVE' || type === 'LEAVE') ? row.leave_type : '';
    const allowEl = document.getElementById('allowNonWorkday');
    submitStatus(dateStr, type, secondary, leave, note, allowEl ? allowEl.checked : false, type === '');
}

function setDateAndCycle(dateStr, currentStatus) {
    document.getElementById('selectedDate').value = dateStr;
    const order = ['OFFICE', 'REMOTE', 'LEAVE', 'SICK'];
    const currentIdx = order.indexOf(currentStatus || '');
    if (currentIdx === -1) {
        setStatus('OFFICE');
    } else if (currentIdx === order.length - 1) {
        if (confirm('Bu durumu silmek istediğinize emin misiniz?')) {
            const form = document.createElement('form');
            form.method = 'POST';
            form.appendChild(makeHidden('action', 'delete_status'));
            form.appendChild(makeHidden('csrf_token', CSRF_TOKEN));
            form.appendChild(makeHidden('date', dateStr));
            if (FORM_USER_ID) form.appendChild(makeHidden('user_id', FORM_USER_ID));
            document.body.appendChild(form);
            form.submit();
        }
    } else {
        setStatus(order[currentIdx + 1]);
    }
}

let ctxDate = '';
let ctxPrimary = '';
let ctxFromForm = false;

function closeStatusContextMenu() {
    const menu = document.getElementById('statusContextMenu');
    if (menu) menu.classList.add('hidden');
}

function openStatusContextMenu(e, currentType, dateStr, fromForm) {
    e.preventDefault();
    ctxDate = dateStr || document.getElementById('selectedDate').value;
    ctxFromForm = !!fromForm;
    document.getElementById('selectedDate').value = ctxDate;

    const row = getStatusRow(ctxDate);
    ctxPrimary = currentType || row.type || 'OFFICE';
    const currentSecondary = row.secondary_type || '';
    const currentLeave = row.leave_type || '';

    const menu = document.getElementById('statusContextMenu');
    const body = document.getElementById('statusContextBody');
    const title = document.getElementById('statusContextTitle');
    title.textContent = ctxDate + ' · ' + (STATUS_LABELS[ctxPrimary] || ctxPrimary);

    let html = '<div class="font-semibold text-gray-700 dark:text-gray-200 mb-1">2. giriş ekle / düzenle</div>';
    html += '<div class="flex flex-wrap gap-1 mb-2">';
    ['', 'OFFICE', 'REMOTE', 'LEAVE', 'SICK'].forEach(function(sec) {
        if (sec === ctxPrimary) return;
        const active = (currentSecondary === sec) ? 'bg-violet-600 text-white border-violet-600' : 'border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700';
        html += '<button type="button" data-sec="' + sec + '" class="sec-btn px-2 py-1 rounded border text-xs ' + active + '" onclick="chooseSecondary(\'' + sec + '\')">' + (STATUS_LABELS[sec] || 'Yok') + '</button>';
    });
    html += '</div>';

    html += '<div id="leaveTypeRow" class="' + ((currentSecondary === 'LEAVE' || ctxPrimary === 'LEAVE') ? '' : 'hidden') + ' mb-2">';
    html += '<label class="block text-[11px] text-gray-500 mb-1">İzin türü</label>';
    html += '<select id="ctxLeaveType" class="w-full px-2 py-1 text-xs rounded border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700">';
    html += '<option value="">Belirtilmedi</option>';
    Object.keys(LEAVE_TYPE_LABELS).forEach(function(key) {
        html += '<option value="' + key + '"' + (currentLeave === key ? ' selected' : '') + '>' + LEAVE_TYPE_LABELS[key] + '</option>';
    });
    html += '</select></div>';

    html += '<label class="flex items-center gap-1.5 text-[11px] text-gray-500 mb-2 cursor-pointer">';
    html += '<input type="checkbox" id="ctxAllowNonWorkday" class="rounded"> Hafta sonu / tatil gününe izin ver';
    html += '</label>';

    html += '<div class="flex gap-1">';
    html += '<button type="button" class="flex-1 px-2 py-1 rounded bg-blue-600 text-white hover:bg-blue-700" onclick="saveStatusContext()">Kaydet</button>';
    html += '<button type="button" class="px-2 py-1 rounded border border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700" onclick="closeStatusContextMenu()">Kapat</button>';
    html += '</div>';

    body.innerHTML = html;
    menu.classList.remove('hidden');
    menu.style.left = Math.min(e.clientX, window.innerWidth - 260) + 'px';
    menu.style.top = Math.min(e.clientY, window.innerHeight - 300) + 'px';
    menu._secondary = currentSecondary;
    return false;
}

function chooseSecondary(sec) {
    const menu = document.getElementById('statusContextMenu');
    menu._secondary = sec;
    const row = document.getElementById('leaveTypeRow');
    if (row) row.classList.toggle('hidden', !(sec === 'LEAVE' || ctxPrimary === 'LEAVE'));
    const activeColor = 'sec-btn px-2 py-1 rounded border text-xs bg-violet-600 text-white border-violet-600';
    const idleColor = 'sec-btn px-2 py-1 rounded border text-xs border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700';
    Array.prototype.forEach.call(document.querySelectorAll('#statusContextBody .sec-btn'), function(b) {
        b.className = (b.getAttribute('data-sec') === sec) ? activeColor : idleColor;
    });
}

function saveStatusContext() {
    const menu = document.getElementById('statusContextMenu');
    const secondary = menu._secondary || '';
    const leaveSel = document.getElementById('ctxLeaveType');
    const allowEl = document.getElementById('ctxAllowNonWorkday');
    const noteEl = document.getElementById('statusNote');
    const note = (ctxFromForm && noteEl) ? noteEl.value : getStatusRow(ctxDate).note;
    closeStatusContextMenu();
    submitStatus(ctxDate, ctxPrimary, secondary, leaveSel ? leaveSel.value : '', note, allowEl ? allowEl.checked : false, false);
}

document.addEventListener('click', function(e) {
    const menu = document.getElementById('statusContextMenu');
    if (!menu || menu.classList.contains('hidden')) return;
    if (!menu.contains(e.target)) closeStatusContextMenu();
});

document.getElementById('rangeEnd').addEventListener('change', function() {
    const start = document.getElementById('selectedDate').value;
    const end = this.value;
    if (start && end) {
        document.getElementById('rangeDisplay').innerHTML = start + ' — ' + end;
        document.getElementById('rangeDisplay').classList.remove('hidden');
    }
});

// Initialize
if (document.getElementById('rangeMode').checked) {
    document.getElementById('rangeEndDiv').classList.remove('hidden');
}
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
