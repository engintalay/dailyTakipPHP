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
foreach ($allMissingStatus as $mu) {
    if (isset($mu['user']['id']) && $mu['user']['id'] === $effectiveUserId) {
        $personalMissingDates = $mu['missing_dates'];
        break;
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
                $rangeEndDel = isset($_POST['range_end']) ? $_POST['range_end'] : '';
                $userId = $isAdmin && !empty($_POST['user_id']) ? $_POST['user_id'] : $effectiveUserId;
                $allowNonWorkdayDel = !empty($_POST['allow_non_workday']);
                $deleted = 0;
                $delStart = new DateTime($date);
                $delEnd = $rangeEndDel ? new DateTime($rangeEndDel) : clone $delStart;
                if ($delEnd < $delStart) { $tmpD = $delStart; $delStart = $delEnd; $delEnd = $tmpD; }
                for ($d = clone $delStart; $d <= $delEnd; $d->modify('+1 day')) {
                    $dateStrDel = $d->format('Y-m-d');
                    if (!$allowNonWorkdayDel && getNonWorkdayReason($dateStrDel) !== '') continue;
                    deleteDailyStatus($userId, $dateStrDel);
                    $deleted++;
                }
                flash('success', 'Silindi: ' . $deleted . ' gün');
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

<div class="flex flex-col gap-2 lg:h-[calc(100vh-3rem)] lg:min-h-0">
    <div class="flex flex-wrap items-center gap-x-3 gap-y-1">
        <h1 class="text-xl font-bold">Durum Takibi</h1>
        <span class="text-xs text-gray-500"><?php echo escapeHtml($label ?? $currentUser['name']); ?></span>
        <?php if ($isAdmin): ?>
        <form method="GET" class="flex items-center gap-1 ml-auto">
            <select name="userId" onchange="this.form.submit()" class="px-2 py-1 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                <option value="">Kendim (<?php echo escapeHtml($currentUser['name']); ?>)</option>
                <?php foreach ($users as $u): if ($u['id'] === $currentUser['id']) continue; ?>
                <option value="<?php echo $u['id']; ?>" <?php echo $targetUserId === $u['id'] ? 'selected' : ''; ?>><?php echo escapeHtml($u['name']); ?></option>
                <?php endforeach; ?>
            </select>
            <input type="hidden" name="date" value="<?php echo escapeHtml($selectedDate); ?>">
        </form>
        <?php endif; ?>
    </div>

    <?php if ($missingToday || !empty($personalMissingDates)): ?>
    <?php
        $missingChips = '';
        foreach ($personalMissingDates as $d) { $missingChips .= date('d.m', strtotime($d)) . ' '; }
    ?>
    <p class="text-xs px-2 py-1 rounded bg-amber-50 text-amber-800 border border-amber-200 dark:bg-amber-950/30 dark:text-amber-200 truncate"
       title="<?php echo escapeHtml(trim($missingChips)); ?>">
        ⚠️ <?php if ($missingToday): ?>Bugünün durumu eksik· <?php endif; ?><?php if (!empty($personalMissingDates)): ?>Son 7 günde <?php echo count($personalMissingDates); ?> eksik gün: <?php echo escapeHtml(trim($missingChips)); ?><?php endif; ?>
    </p>
    <?php endif; ?>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-2 shrink-0">
        <form method="POST" id="statusForm">
            <input type="hidden" name="action" value="set_status">
            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
            <input type="hidden" name="type" id="draftType" value="">
            <input type="hidden" name="secondary_type" id="draftSecondary" value="">
            <input type="hidden" name="leave_type" id="draftLeave" value="">
            <?php if ($isAdmin && $targetUserId): ?><input type="hidden" name="user_id" value="<?php echo escapeHtml($targetUserId); ?>"><?php endif; ?>

            <div class="grid grid-cols-2 lg:grid-cols-4 gap-2">
                <div>
                    <label class="block text-[11px] text-gray-500">Başlangıç</label>
                    <input type="date" name="date" id="selectedDate" value="<?php echo escapeHtml($selectedDate); ?>"
                           class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                </div>
                <div>
                    <label class="block text-[11px] text-gray-500">Bitiş</label>
                    <input type="date" name="range_end" id="rangeEnd" value="<?php echo isset($_GET['range_end']) ? escapeHtml($_GET['range_end']) : $selectedDate; ?>"
                           class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                </div>
                <div>
                    <label class="block text-[11px] text-gray-500">2. giriş</label>
                    <select id="secondarySelect" class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                        <option value="">Yok</option>
                        <option value="OFFICE">🏢 Ofiste</option>
                        <option value="REMOTE">🏠 Remote</option>
                        <option value="LEAVE">🌴 İzinli</option>
                        <option value="SICK">🤒 Hasta</option>
                    </select>
                </div>
                <div id="leaveTypeWrap">
                    <label class="block text-[11px] text-gray-500">İzin türü</label>
                    <select id="draftLeaveSelect" class="w-full px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700">
                        <option value="">Belirtilmedi</option>
                        <?php foreach (getLeaveTypeLabels() as $lk => $lv): ?>
                        <option value="<?php echo escapeHtml($lk); ?>"><?php echo escapeHtml($lv); ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
            </div>

            <div class="flex flex-wrap items-center gap-1.5 mt-2">
                <?php
                $pillOptions = array(
                    STATUS_OFFICE => array('label' => '🏢 Ofiste', 'data' => 'status-pill'),
                    STATUS_REMOTE => array('label' => '🏠 Remote', 'data' => 'status-pill'),
                    STATUS_LEAVE  => array('label' => '🌴 İzinli', 'data' => 'status-pill'),
                    STATUS_SICK   => array('label' => '🤒 Hasta', 'data' => 'status-pill'),
                    ''            => array('label' => '❌ Boş', 'data' => 'status-pill'),
                );
                foreach ($pillOptions as $ptype => $popt):
                ?>
                <button type="button" class="draft-pill px-2.5 py-1.5 text-xs rounded-full border transition-all"
                        data-type="<?php echo escapeHtml($ptype); ?>"
                        oncontextmenu="return openStatusContextMenu(event, '<?php echo $ptype; ?>', document.getElementById('selectedDate').value, true)"
                        title="Sol tık: seç · Sağ tık: 2. giriş / izin türü"><?php echo $popt['label']; ?></button>
                <?php endforeach; ?>
                <span id="rangeSummary" class="text-[11px] text-gray-500 ml-1"></span>
            </div>

            <div class="flex flex-wrap items-center gap-2 mt-2">
                <input type="text" name="note" id="statusNote" value="<?php echo $status ? escapeHtml($status['note']) : ''; ?>"
                       class="flex-1 min-w-[140px] px-2 py-1.5 text-xs border border-gray-300 dark:border-gray-600 rounded bg-white dark:bg-gray-700"
                       placeholder="Not (isteğe bağlı)...">
                <label class="inline-flex items-center gap-1 text-[11px] text-gray-500 cursor-pointer whitespace-nowrap">
                    <input type="checkbox" name="allow_non_workday" id="allowNonWorkday" value="1" class="rounded border-gray-300 dark:border-gray-600">
                    Hafta sonu/tatile izin ver
                </label>
                <button type="submit" id="saveStatusBtn" class="px-3 py-1.5 text-xs font-semibold rounded bg-blue-600 text-white hover:bg-blue-700">Kaydet</button>
            </div>
            <p class="mt-1 text-[10px] text-gray-400">Takvimde basılı tutup sürükleyerek aralık seçin; değişiklikler yalnızca **Kaydet** ile kesinleşir.</p>
        </form>
    </div>

    <div id="statusContextMenu" class="hidden fixed z-50 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg shadow-xl p-3 text-xs w-[240px]">
        <div id="statusContextTitle" class="font-semibold text-gray-700 dark:text-gray-200 mb-2">Durum seçenekleri</div>
        <div id="statusContextBody" class="space-y-1"></div>
    </div>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg p-2 flex flex-col flex-1 min-h-0">
        <div class="flex items-center justify-between mb-1 shrink-0">
            <h2 class="text-xs font-semibold">Takvim <span class="font-normal text-gray-400">(aralık seçmek için basılı tutup sürükleyin)</span></h2>
            <div class="flex items-center gap-1">
                <button onclick="window.location.href='<?php echo APP_URL; ?>pages/status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' -1 month')); ?><?php echo $targetUserId ? '&userId=' . $targetUserId : ''; ?>'" class="px-2 py-0.5 text-[11px] border border-gray-300 dark:border-gray-600 rounded hover:bg-gray-100 dark:hover:bg-gray-700">←</button>
                <span class="px-2 py-0.5 text-[11px] font-medium"><?php echo escapeHtml($monthLabel); ?></span>
                <button onclick="window.location.href='<?php echo APP_URL; ?>pages/status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' +1 month')); ?><?php echo $targetUserId ? '&userId=' . $targetUserId : ''; ?>'" class="px-2 py-0.5 text-[11px] border border-gray-300 dark:border-gray-600 rounded hover:bg-gray-100 dark:hover:bg-gray-700">→</button>
            </div>
        </div>

        <div class="grid grid-cols-7 gap-[1px] shrink-0">
            <?php foreach (array('Pzt','Sal','Çar','Per','Cum','Cmt','Paz') as $d): ?>
            <div class="text-center text-[10px] font-medium text-gray-500 dark:text-gray-400 py-0.5"><?php echo $d; ?></div>
            <?php endforeach; ?>
        </div>

        <div id="statusCalendar" class="grid grid-cols-7 gap-[1px] flex-1 min-h-0 select-none" style="touch-action:none; grid-auto-rows:minmax(0,1fr);">
            <?php for ($i = 0; $i < $firstDay; $i++): ?>
            <div></div>
            <?php endfor; ?>

            <?php for ($day = 1; $day <= $daysInMonth; $day++):
                $dateStr = sprintf('%s-%02d-%02d', $year, $month, $day);
                $isToday = $dateStr === date('Y-m-d');
                $status = isset($statusMap[$dateStr]) ? $statusMap[$dateStr] : null;
                $cellRow = isset($statusRowMap[$dateStr]) ? $statusRowMap[$dateStr] : null;
                $cellDisplay = getDailyStatusDisplay($cellRow ? $cellRow : '');
                $dow = (int)date('w', mktime(0, 0, 0, $month, $day, $year));
                $isWeekend = ($dow === 0 || $dow === 6);
                $holiday = isset($holidayMap[$dateStr]) ? $holidayMap[$dateStr] : null;
                $isHalfDay = $holiday && !empty($holiday['is_half_day']);
                $holidayName = $holiday ? $holiday['name'] : '';
                if ($holiday) {
                    $paint = $isHalfDay
                        ? 'bg-orange-100 text-orange-800 border-orange-300 dark:bg-orange-900/40 dark:text-orange-300 dark:border-orange-700'
                        : 'bg-red-100 text-red-800 border-red-300 dark:bg-red-900/40 dark:text-red-300 dark:border-red-700';
                } elseif ($isWeekend) {
                    $paint = 'bg-gray-100 text-gray-500 border-gray-300 dark:bg-gray-700/50 dark:text-gray-400 dark:border-gray-600';
                } elseif ($status) {
                    $paint = getStatusColorClass($status);
                } else {
                    $paint = 'border-gray-300 dark:border-gray-600 text-gray-500';
                }
            ?>
            <div class="cal-cell flex flex-col items-center justify-center text-center text-xs border py-0.5 px-0.5 rounded-sm overflow-hidden <?php echo $paint; ?><?php echo $isToday ? ' ring-1 ring-blue-400' : ''; ?>"
                 data-date="<?php echo $dateStr; ?>"
                 title="<?php echo escapeHtml(($holidayName !== '' ? $holidayName . ($isHalfDay ? ' (yarım gün)' : '') : ($isWeekend ? 'Hafta sonu' : '')) . ($status ? ' · ' . $cellDisplay['label'] : '')); ?>">
                <div class="font-semibold leading-tight"><?php echo $day; ?></div>
                <?php if ($holiday && !$status): ?><div class="text-xl leading-tight"><?php echo $isHalfDay ? '🕐' : '🎉'; ?></div>
                <?php elseif ($status): ?><div class="text-xl leading-tight"><?php echo escapeHtml($cellDisplay['emoji']); ?></div><?php endif; ?>
            </div>
            <?php endfor; ?>
        </div>

        <div class="flex flex-wrap gap-x-3 gap-y-0.5 mt-1 text-[10px] text-gray-500 dark:text-gray-400 shrink-0">
            <span>🏢 Ofiste</span><span>🏠 Remote</span><span>🌴 İzinli</span><span>🤒 Hasta</span>
            <span class="text-red-600 dark:text-red-400">🎉 Resmi tatil</span>
            <span class="text-orange-600 dark:text-orange-400">🕐 Yarım gün</span>
            <span class="text-indigo-600 dark:text-indigo-400">▣ Seçili aralık</span>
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
const STORAGE_KEY = 'statusDraft:' + (FORM_USER_ID || '<?php echo escapeHtml($effectiveUserId); ?>');
const HAS_GET_DATE = <?php echo isset($_GET['date']) ? 'true' : 'false'; ?>;

const draft = { type: '', secondary_type: '', leave_type: '' };

function parseDate(v) { const p = (v || '').split('-'); return (p.length === 3) ? new Date(+p[0], +p[1] - 1, +p[2]) : null; }
function fmtDate(d) {
    const pad = function(n) { return (n < 10 ? '0' : '') + n; };
    return d.getFullYear() + '-' + pad(d.getMonth() + 1) + '-' + pad(d.getDate());
}
function getRange() {
    let a = parseDate(document.getElementById('selectedDate').value);
    let b = parseDate(document.getElementById('rangeEnd').value);
    if (!a) return null;
    if (!b) b = a;
    return a <= b ? { start: a, end: b } : { start: b, end: a };
}
function countWorkdays(range) {
    let n = 0;
    for (let d = new Date(range.start); d <= range.end; d.setDate(d.getDate() + 1)) {
        const dow = d.getDay();
        if (dow !== 0 && dow !== 6) n++;
    }
    return n;
}
function fmtTR(d) { return d.toLocaleDateString('tr-TR', { day: '2-digit', month: 'short' }); }

function persistDraft() {
    try {
        sessionStorage.setItem(STORAGE_KEY, JSON.stringify({
            start: document.getElementById('selectedDate').value,
            end: document.getElementById('rangeEnd').value,
            type: draft.type, secondary_type: draft.secondary_type, leave_type: draft.leave_type,
            note: document.getElementById('statusNote').value,
            allow: document.getElementById('allowNonWorkday').checked
        }));
    } catch (e) { /* yok say */ }
}

function paintRange() {
    const range = getRange();
    document.querySelectorAll('.cal-cell').forEach(function(cell) {
        cell.classList.remove('ring-2', 'ring-indigo-500', 'z-10', 'relative', 'font-semibold');
        if (!range) return;
        const d = parseDate(cell.getAttribute('data-date'));
        if (!d) return;
        if (d >= range.start && d <= range.end) {
            cell.classList.add('ring-2', 'ring-indigo-500', 'relative', 'z-10');
            if (d.getTime() === range.start.getTime() || d.getTime() === range.end.getTime()) {
                cell.classList.add('font-semibold');
            }
        }
    });
    const summary = document.getElementById('rangeSummary');
    const saveBtn = document.getElementById('saveStatusBtn');
    if (!range) { summary.textContent = ''; return; }
    const total = Math.round((range.end - range.start) / 86400000) + 1;
    const work = countWorkdays(range);
    const parts = [fmtTR(range.start) + ' – ' + fmtTR(range.end), total + ' gün', work + ' iş günü'];
    if (draft.type) {
        let label = STATUS_LABELS[draft.type] || draft.type;
        if (draft.secondary_type) label += ' + ' + (STATUS_LABELS[draft.secondary_type] || draft.secondary_type);
        if (draft.leave_type && (draft.type === 'LEAVE' || draft.secondary_type === 'LEAVE')) {
            label += ' (' + (LEAVE_TYPE_LABELS[draft.leave_type] || draft.leave_type) + ')';
        }
        parts.push(label);
    } else {
        parts.push('Boş (silinecek)');
    }
    summary.textContent = parts.join(' · ');
    saveBtn.textContent = draft.type === '' ? ('Kaydet · Sil (' + total + ' gün)') : ('Kaydet (' + total + ' gün)');
}

function syncDraftUI() {
    document.getElementById('draftType').value = draft.type;
    document.getElementById('draftSecondary').value = draft.secondary_type;
    document.getElementById('draftLeave').value = draft.leave_type;
    document.getElementById('secondarySelect').value = draft.secondary_type;
    document.getElementById('draftLeaveSelect').value = draft.leave_type;
    const showLeave = (draft.type === 'LEAVE' || draft.secondary_type === 'LEAVE');
    document.getElementById('leaveTypeWrap').style.opacity = showLeave ? '1' : '0.45';
    document.querySelectorAll('.draft-pill').forEach(function(btn) {
        const active = btn.getAttribute('data-type') === draft.type;
        btn.classList.toggle('border-blue-600', active);
        btn.classList.toggle('bg-blue-600', active);
        btn.classList.toggle('text-white', active);
        btn.classList.toggle('shadow-md', active);
        btn.classList.toggle('border-gray-300', !active);
    });
    paintRange();
    persistDraft();
}

function selectStatus(type) {
    draft.type = type || '';
    if (draft.secondary_type === draft.type) draft.secondary_type = '';
    if (draft.type !== 'LEAVE' && draft.secondary_type !== 'LEAVE') draft.leave_type = '';
    syncDraftUI();
}

document.querySelectorAll('.draft-pill').forEach(function(btn) {
    btn.addEventListener('click', function() { selectStatus(btn.getAttribute('data-type')); });
});
document.getElementById('secondarySelect').addEventListener('change', function() {
    draft.secondary_type = this.value;
    if (draft.secondary_type === draft.type) draft.secondary_type = '';
    if (draft.type !== 'LEAVE' && draft.secondary_type !== 'LEAVE') draft.leave_type = '';
    syncDraftUI();
});
document.getElementById('draftLeaveSelect').addEventListener('change', function() {
    draft.leave_type = this.value;
    syncDraftUI();
});
document.getElementById('statusNote').addEventListener('input', persistDraft);
document.getElementById('allowNonWorkday').addEventListener('change', persistDraft);

// Tarih alanları -> anlik isaretleme
['selectedDate', 'rangeEnd'].forEach(function(id) {
    document.getElementById(id).addEventListener('input', function() {
        const otherId = id === 'selectedDate' ? 'rangeEnd' : 'selectedDate';
        const other = document.getElementById(otherId);
        if (!other.value && this.value) other.value = this.value;
        const r = getRange();
        if (r) {
            document.getElementById('selectedDate').value = fmtDate(r.start);
            document.getElementById('rangeEnd').value = fmtDate(r.end);
        }
        paintRange(); persistDraft();
    });
});

// Takvimde basili tutup surukleyerek aralik secimi
let dragStart = null, dragging = false;
const cal = document.getElementById('statusCalendar');
cal.addEventListener('pointerdown', function(e) {
    const cell = e.target.closest('.cal-cell');
    if (!cell) return;
    e.preventDefault();
    dragStart = cell.getAttribute('data-date');
    dragging = true;
    document.getElementById('selectedDate').value = dragStart;
    document.getElementById('rangeEnd').value = dragStart;
    paintRange();
});
cal.addEventListener('pointerover', function(e) {
    if (!dragging || !dragStart) return;
    const cell = e.target.closest('.cal-cell');
    if (!cell) return;
    const cur = cell.getAttribute('data-date');
    if (cur === document.getElementById('rangeEnd').value) return;
    const a = parseDate(dragStart), b = parseDate(cur);
    if (!a || !b) return;
    const lo = a <= b ? a : b, hi = a <= b ? b : a;
    document.getElementById('selectedDate').value = fmtDate(lo);
    document.getElementById('rangeEnd').value = fmtDate(hi);
    paintRange();
});
document.addEventListener('pointerup', function() {
    if (!dragging) return;
    dragging = false; dragStart = null;
    paintRange(); persistDraft();
});

// Kaydet: Bos secilirse onay al
document.getElementById('statusForm').addEventListener('submit', function(e) {
    syncDraftUI();
    const allowEl2 = document.getElementById('allowNonWorkday');
    const rangeNow = getRange();
    if (rangeNow && !allowEl2.checked && countWorkdays(rangeNow) === 0) {
        if (confirm('Seçili aralık yalnızca hafta sonu günleri içeriyor. Bu günlere de durum girilsin mi?')) {
            allowEl2.checked = true;
            persistDraft();
        } else {
            e.preventDefault();
            return;
        }
    }
    if (draft.type === '') {
        const r = getRange();
        const total = r ? (Math.round((r.end - r.start) / 86400000) + 1) : 1;
        if (!confirm('Seçili aralıktaki (' + total + ' gün) durum kayıtları silinecek. Emin misiniz?')) {
            e.preventDefault();
            return;
        }
        const hidden = document.createElement('input');
        hidden.type = 'hidden'; hidden.name = 'delete_if_empty'; hidden.value = '1';
        this.appendChild(hidden);
    }
});

// Sag tik menusu: yalnizca hazirlik durumunu gunceller, POST atilmaz
let ctxPrimary = '';

function closeStatusContextMenu() {
    const menu = document.getElementById('statusContextMenu');
    if (menu) menu.classList.add('hidden');
}

function openStatusContextMenu(e, currentType, dateStr, fromForm) {
    e.preventDefault();
    selectStatus(currentType || '');
    ctxPrimary = currentType || '';

    const menu = document.getElementById('statusContextMenu');
    const body = document.getElementById('statusContextBody');
    const title = document.getElementById('statusContextTitle');
    title.textContent = (STATUS_LABELS[ctxPrimary] || ctxPrimary || 'Boş') + ' · 2. giriş düzenle';

    let html = '<div class="flex flex-wrap gap-1 mb-2">';
    ['', 'OFFICE', 'REMOTE', 'LEAVE', 'SICK'].forEach(function(sec) {
        if (sec === ctxPrimary) return;
        const active = (draft.secondary_type === sec) ? 'bg-violet-600 text-white border-violet-600' : 'border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700';
        html += '<button type="button" data-sec="' + sec + '" class="sec-btn px-2 py-1 rounded border text-xs ' + active + '" onclick="chooseSecondary(\'' + sec + '\')">' + (STATUS_LABELS[sec] || 'Yok') + '</button>';
    });
    html += '</div>';

    html += '<div id="leaveTypeRow" class="' + ((draft.secondary_type === 'LEAVE' || ctxPrimary === 'LEAVE') ? '' : 'hidden') + ' mb-2">';
    html += '<label class="block text-[11px] text-gray-500 mb-1">İzin türü</label>';
    html += '<select id="ctxLeaveType" class="w-full px-2 py-1 text-xs rounded border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700">';
    html += '<option value="">Belirtilmedi</option>';
    Object.keys(LEAVE_TYPE_LABELS).forEach(function(key) {
        html += '<option value="' + key + '"' + (draft.leave_type === key ? ' selected' : '') + '>' + LEAVE_TYPE_LABELS[key] + '</option>';
    });
    html += '</select></div>';

    html += '<div class="flex gap-1">';
    html += '<button type="button" class="flex-1 px-2 py-1 rounded bg-blue-600 text-white hover:bg-blue-700" onclick="saveStatusContext()">Uygula</button>';
    html += '<button type="button" class="px-2 py-1 rounded border border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700" onclick="closeStatusContextMenu()">Kapat</button>';
    html += '</div>';

    body.innerHTML = html;
    menu.classList.remove('hidden');
    menu.style.left = Math.min(e.clientX, window.innerWidth - 260) + 'px';
    menu.style.top = Math.min(e.clientY, window.innerHeight - 260) + 'px';
    menu._secondary = draft.secondary_type;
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
    const leaveSel = document.getElementById('ctxLeaveType');
    draft.secondary_type = menu._secondary || '';
    draft.leave_type = leaveSel ? leaveSel.value : '';
    if (draft.type !== 'LEAVE' && draft.secondary_type !== 'LEAVE') draft.leave_type = '';
    closeStatusContextMenu();
    syncDraftUI();
}

document.addEventListener('click', function(e) {
    const menu = document.getElementById('statusContextMenu');
    if (!menu || menu.classList.contains('hidden')) return;
    if (!menu.contains(e.target)) closeStatusContextMenu();
});

// Baslangic durumu: URL'de tarih yoksa sessionStorage, yoksa secili gunun kaydi
(function initDraft() {
    let restored = false;
    if (!HAS_GET_DATE) {
        try {
            const raw = sessionStorage.getItem(STORAGE_KEY);
            if (raw) {
                const saved = JSON.parse(raw);
                if (saved.start && saved.end) {
                    document.getElementById('selectedDate').value = saved.start;
                    document.getElementById('rangeEnd').value = saved.end;
                    if (saved.note != null) document.getElementById('statusNote').value = saved.note;
                    if (saved.allow != null) document.getElementById('allowNonWorkday').checked = !!saved.allow;
                    draft.type = saved.type || '';
                    draft.secondary_type = saved.secondary_type || '';
                    draft.leave_type = saved.leave_type || '';
                    restored = true;
                }
            }
        } catch (e) { /* yok say */ }
    }
    if (!restored) {
        const row = getStatusRow(document.getElementById('selectedDate').value);
        draft.type = row.type || '';
        draft.secondary_type = row.secondary_type || '';
        draft.leave_type = row.leave_type || '';
        document.getElementById('rangeEnd').value = document.getElementById('selectedDate').value;
    }
    syncDraftUI();
})();
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
