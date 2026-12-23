<?php
/**
 * Team Status Calendar page
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isAdmin($currentUser);
$effectiveUserId = getEffectiveUserId();

// Get all active users
$users = getAllUsers(true);

// Current month
$currentMonth = isset($_GET['month']) ? $_GET['month'] : date('Y-m');
$today = date('Y-m-d');
list($year, $month) = explode('-', $currentMonth);
$monthNames = array('', 'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran', 'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık');
$monthLabel = $monthNames[(int)$month] . ' ' . $year;
$daysInMonth = (int)date('t', mktime(0, 0, 0, $month, 1, $year));
$firstDay = (int)date('w', mktime(0, 0, 0, $month, 1, $year));
$firstDay = $firstDay === 0 ? 6 : $firstDay - 1; // Mon=0

// Get statuses for the month
$monthStart = sprintf('%s-%02d-01', $year, $month);
$monthEnd = sprintf('%s-%02d-%02d', $year, $month, $daysInMonth);

$statuses = getDailyStatuses(array(
    'start_date' => $monthStart,
    'end_date' => $monthEnd
));

$statusRowMap = array();
$statusMap = array();
foreach ($statuses as $s) {
    $key = $s['user_id'] . '-' . $s['date'];
    $statusRowMap[$key] = $s;
    $statusMap[$key] = $s['type'];
}

// Tatil boyamasi icin: resmi tatiller (tam gun / yarim gun)
$holidayMap = array();
foreach (getHolidays() as $h) {
    $holidayMap[$h['date']] = $h;
}

// Handle click to cycle status
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['action'])) {
    $csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
    if (verifyCsrfToken($csrf)) {
        if ($_POST['action'] === 'cycle_status') {
            $userId = $_POST['user_id'];
            $dateStr = $_POST['date'];
            $currentType = isset($_POST['current_type']) ? $_POST['current_type'] : '';

            // Verify admin or own status
            if (!$isAdmin && $userId !== getEffectiveUserId()) {
                jsonResponse(array('error' => 'Unauthorized'), 403);
            }

            if (isset($_POST['type'])) {
                $type = $_POST['type'];
                if ($type === '') {
                    deleteDailyStatus($userId, $dateStr);
                    jsonResponse(array('success' => true));
                }
                $secondaryType = isset($_POST['secondary_type']) ? $_POST['secondary_type'] : '';
                $leaveType = isset($_POST['leave_type']) ? $_POST['leave_type'] : '';
                $note = isset($_POST['note']) ? $_POST['note'] : '';
                $allowNonWorkday = !empty($_POST['allow_non_workday']);
                $result = setDailyStatus($userId, $dateStr, $type, $note, array(
                    'allow_non_workday' => $allowNonWorkday,
                    'secondary_type' => $secondaryType,
                    'leave_type' => $leaveType,
                ));
                if (isset($result['error'])) jsonResponse(array('error' => $result['error']), 400);
                jsonResponse(array('success' => true));
            }

            $order = array(STATUS_OFFICE, STATUS_REMOTE, STATUS_LEAVE, STATUS_SICK);
            $currentIdx = array_search($currentType, $order);

            if ($currentIdx === false) {
                // No status, set to OFFICE
                setDailyStatus($userId, $dateStr, STATUS_OFFICE);
            } elseif ($currentIdx === count($order) - 1) {
                // Last status, delete
                deleteDailyStatus($userId, $dateStr);
            } else {
                // Next status
                setDailyStatus($userId, $dateStr, $order[$currentIdx + 1]);
            }

            jsonResponse(array('success' => true));
            exit;
        }
    }
    jsonResponse(array('error' => 'Invalid request'), 400);
}

$pageTitle = 'Ekip Durum Takvimi';
$currentPath = 'pages/team-status.php';
?>
<?php include __DIR__ . '/../includes/header.php'; ?>

<div class="space-y-6">
    <div class="flex items-center justify-between">
        <h1 class="text-2xl font-bold">Ekip Durum Takvimi</h1>
        <div class="flex gap-2">
            <a href="<?php echo APP_URL; ?>pages/team-status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' -1 month')); ?>"
               class="px-3 py-1 text-sm border border-gray-300 dark:border-gray-600 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700">←</a>
            <span class="px-3 py-1 text-sm font-medium"><?php echo escapeHtml($monthLabel); ?></span>
            <a href="<?php echo APP_URL; ?>pages/team-status.php?month=<?php echo date('Y-m', strtotime($currentMonth . ' +1 month')); ?>"
               class="px-3 py-1 text-sm border border-gray-300 dark:border-gray-600 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700">→</a>
        </div>
    </div>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl overflow-x-auto">
        <table class="w-full text-xs">
            <thead>
                <tr class="bg-gray-50 dark:bg-gray-700/50">
                    <th class="text-left p-2 font-medium sticky left-0 bg-gray-50 dark:bg-gray-700/50 z-10 min-w-[100px]">İsim</th>
                    <?php for ($day = 1; $day <= $daysInMonth; $day++):
                        $dow = (int)date('w', mktime(0, 0, 0, $month, $day, $year));
                        $isWeekend = $dow === 0 || $dow === 6;
                        $dateStr = sprintf('%s-%02d-%02d', $year, $month, $day);
                        $isToday = $dateStr === $today;
                        $dayNames = array('Pzt','Sal','Çar','Per','Cum','Cmt','Paz');
                        $dayName = $dayNames[$dow === 0 ? 6 : $dow - 1];
                        $holiday = isset($holidayMap[$dateStr]) ? $holidayMap[$dateStr] : null;
                        $isHalfDay = $holiday && !empty($holiday['is_half_day']);
                        $holidayName = $holiday ? $holiday['name'] . ($isHalfDay ? ' (yarım gün)' : '') : '';
                        // Baslik boyamasi: tatil > hafta sonu
                        if ($holiday) {
                            $headPaint = $isHalfDay
                                ? 'bg-orange-200 text-orange-900 dark:bg-orange-800 dark:text-orange-100'
                                : 'bg-red-200 text-red-900 dark:bg-red-800 dark:text-red-100';
                        } elseif ($isWeekend) {
                            $headPaint = 'bg-slate-200 text-slate-800 dark:bg-slate-600 dark:text-white';
                        } else {
                            $headPaint = '';
                        }
                    ?>
                    <th title="<?php echo $holidayName !== '' ? escapeHtml($holidayName) : ($isToday ? 'Bugün' : ($isWeekend ? 'Hafta sonu' : '')); ?>" class="text-center p-1 font-medium min-w-[28px] <?php echo $headPaint; ?> <?php echo $isToday ? 'bg-blue-200 text-blue-950 ring-2 ring-blue-600 ring-inset dark:bg-blue-900 dark:text-blue-100 dark:ring-blue-400' : ''; ?>">
                        <div><?php echo $day; ?></div>
                        <div class="text-gray-500 dark:text-gray-400"><?php echo $dayName; ?></div>
                        <?php if ($holiday): ?><div class="text-[9px] font-bold <?php echo $isHalfDay ? 'text-orange-700 dark:text-orange-200' : 'text-red-700 dark:text-red-200'; ?>"><?php echo $isHalfDay ? 'Yarım' : 'Tatil'; ?></div>
                        <?php elseif ($isToday): ?><div class="text-[9px] font-bold text-blue-700 dark:text-blue-200">Bugün</div><?php endif; ?>
                    </th>
                    <?php endfor; ?>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($users as $u): ?>
                <?php $isSelf = ($u['id'] === $effectiveUserId); ?>
                <tr class="border-t border-gray-200 dark:border-gray-700 <?php echo $isSelf ? 'bg-blue-50/70 dark:bg-blue-950/30 ring-2 ring-blue-400 ring-inset dark:ring-blue-500' : ''; ?>">
                    <td class="p-2 sticky left-0 z-10 <?php echo $isSelf
                        ? 'bg-blue-100 text-blue-900 font-bold border-l-4 border-l-blue-600 dark:bg-blue-900/70 dark:text-blue-100'
                        : 'bg-white font-medium dark:bg-gray-800'; ?>">
                        <?php echo escapeHtml($u['name']); ?>
                        <?php if ($isSelf): ?>
                            <span class="ml-1 px-1.5 py-0.5 rounded-full text-[9px] font-semibold bg-blue-600 text-white align-middle">Sen</span>
                        <?php endif; ?>
                    </td>
                    <?php for ($day = 1; $day <= $daysInMonth; $day++):
                        $dateStr = sprintf('%s-%02d-%02d', $year, $month, $day);
                        $statusKey = $u['id'] . '-' . $dateStr;
                        $status = isset($statusMap[$statusKey]) ? $statusMap[$statusKey] : null;
                        $cellRow = isset($statusRowMap[$statusKey]) ? $statusRowMap[$statusKey] : null;
                        $cellDisplay = getDailyStatusDisplay($cellRow ? $cellRow : '');
                        $dow = (int)date('w', mktime(0, 0, 0, $month, $day, $year));
                        $isWeekend = $dow === 0 || $dow === 6;
                        $isToday = $dateStr === $today;
                        $holiday = isset($holidayMap[$dateStr]) ? $holidayMap[$dateStr] : null;
                        $isHalfDay = $holiday && !empty($holiday['is_half_day']);
                        $cellTitle = $holiday ? $holiday['name'] . ($isHalfDay ? ' (yarım gün)' : '') : '';
                        // Boyama onceligi: tatil > hafta sonu > durum rengi (status.php ile ayni)
                        if ($holiday) {
                            $paint = $isHalfDay
                                ? 'bg-orange-100 text-orange-800 border-orange-300 dark:bg-orange-900/40 dark:text-orange-300 dark:border-orange-700'
                                : 'bg-red-100 text-red-800 border-red-300 dark:bg-red-900/40 dark:text-red-300 dark:border-red-700';
                        } elseif ($isWeekend) {
                            $paint = 'bg-slate-100 dark:bg-slate-800';
                        } elseif ($status) {
                            $paint = getStatusColorClass($status);
                        } else {
                            $paint = 'hover:bg-gray-100 dark:hover:bg-gray-700';
                        }
                    ?>
                    <td onclick="cycleStatus('<?php echo $u['id']; ?>', '<?php echo $dateStr; ?>', '<?php echo $status ?: ''; ?>')"
                        oncontextmenu="return openTeamStatusContextMenu(event, '<?php echo $u['id']; ?>', '<?php echo $dateStr; ?>', '<?php echo escapeHtml($status ? $status : ''); ?>')"
                        data-secondary="<?php echo escapeHtml($cellDisplay['secondary_type']); ?>"
                        data-leave-type="<?php echo escapeHtml($cellDisplay['leave_type']); ?>"
                        title="<?php echo escapeHtml($cellTitle . ($status ? ' · ' . $cellDisplay['label'] : '')); ?>"
                        class="text-center p-1 border-l border-gray-200 dark:border-gray-700 cursor-pointer transition-colors hover:ring-2 hover:ring-blue-500 hover:ring-inset <?php
                            echo $paint;
                            echo $isToday ? ' ring-2 ring-blue-500 ring-inset dark:ring-blue-400' : '';
                        ?>">
                        <?php if ($holiday && !$status): ?>
                            <span class="text-sm"><?php echo $isHalfDay ? '🕐' : '🎉'; ?></span>
                        <?php elseif ($status): ?>
                            <span class="text-sm"><?php echo escapeHtml($cellDisplay['emoji']); ?></span>
                        <?php else: ?>
                            <span class="text-gray-400">-</span>
                        <?php endif; ?>
                    </td>
                    <?php endfor; ?>
                </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>

    <div id="teamStatusContextMenu" class="hidden fixed z-50 bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-lg shadow-xl p-3 text-xs w-[240px]">
        <div id="teamStatusContextTitle" class="font-semibold text-gray-700 dark:text-gray-200 mb-2">Durum seçenekleri</div>
        <div id="teamStatusContextBody" class="space-y-1"></div>
    </div>

    <div class="flex flex-wrap gap-x-4 gap-y-1 text-xs text-gray-500 dark:text-gray-400">
        <span class="px-2 py-1 rounded bg-slate-100 text-slate-700 dark:bg-slate-800 dark:text-slate-200">Hafta sonu</span>
        <span class="px-2 py-1 rounded bg-red-100 text-red-700 dark:bg-red-900/40 dark:text-red-300">🎉 Resmi tatil</span>
        <span class="px-2 py-1 rounded bg-orange-100 text-orange-700 dark:bg-orange-900/40 dark:text-orange-300">🕐 Yarım gün</span>
        <span>🏢 Ofis</span>
        <span>🏠 Remote</span>
        <span>🌴 İzin</span>
        <span>🤒 Hasta</span>
        <span class="text-gray-400">- Boş</span>
        <span class="px-2 py-1 rounded bg-blue-100 text-blue-900 font-semibold dark:bg-blue-900/70 dark:text-blue-100">Sen (geçerli kullanıcı)</span>
    </div>
</div>

<script>
const TEAM_STATUS_LABELS = {
    '': 'Boş',
    'OFFICE': '🏢 Ofiste',
    'REMOTE': '🏠 Remote',
    'LEAVE': '🌴 İzinli',
    'SICK': '🤒 Hasta'
};
const TEAM_LEAVE_TYPE_LABELS = <?php echo json_encode(getLeaveTypeLabels(), JSON_UNESCAPED_UNICODE); ?>;
const TEAM_CSRF_TOKEN = '<?php echo $csrfToken; ?>';

function teamPostStatus(userId, dateStr, type, secondaryType, leaveType, allowNonWorkday) {
    const formData = new FormData();
    formData.append('action', 'cycle_status');
    formData.append('csrf_token', TEAM_CSRF_TOKEN);
    formData.append('user_id', userId);
    formData.append('date', dateStr);
    formData.append('current_type', type || '');
    formData.append('type', type || '');
    formData.append('secondary_type', secondaryType || '');
    formData.append('leave_type', leaveType || '');
    if (allowNonWorkday) formData.append('allow_non_workday', '1');

    return fetch('<?php echo APP_URL; ?>pages/team-status.php', {
        method: 'POST',
        body: formData
    }).then(function(r) { return r.json(); }).then(function(result) {
        if (result.success) {
            window.location.reload();
        } else {
            alert('Hata: ' + (result.error || 'Bilinmeyen hata'));
        }
    }).catch(function(e) {
        alert('İstek başarısız: ' + e.message);
    });
}

async function cycleStatus(userId, dateStr, currentType) {
    const order = ['OFFICE', 'REMOTE', 'LEAVE', 'SICK'];
    const currentIdx = order.indexOf(currentType);

    let newType;
    if (currentIdx === -1) {
        newType = 'OFFICE';
    } else if (currentIdx === order.length - 1) {
        newType = ''; // Delete
    } else {
        newType = order[currentIdx + 1];
    }

    const formData = new FormData();
    formData.append('action', 'cycle_status');
    formData.append('csrf_token', TEAM_CSRF_TOKEN);
    formData.append('user_id', userId);
    formData.append('date', dateStr);
    formData.append('current_type', currentType);

    if (newType) {
        formData.append('type', newType);
    }

    try {
        const response = await fetch('<?php echo APP_URL; ?>pages/team-status.php', {
            method: 'POST',
            body: formData
        });
        const result = await response.json();
        if (result.success) {
            window.location.reload();
        } else {
            alert('Hata: ' + (result.error || 'Bilinmeyen hata'));
        }
    } catch (e) {
        alert('İstek başarısız: ' + e.message);
    }
}

let teamCtx = { userId: '', date: '', primary: '', secondary: '' };

function closeTeamStatusContextMenu() {
    const menu = document.getElementById('teamStatusContextMenu');
    if (menu) menu.classList.add('hidden');
}

function openTeamStatusContextMenu(e, userId, dateStr, primaryType) {
    e.preventDefault();
    const cell = e.currentTarget;
    const currentSecondary = (cell && cell.getAttribute) ? (cell.getAttribute('data-secondary') || '') : '';
    const currentLeave = (cell && cell.getAttribute) ? (cell.getAttribute('data-leave-type') || '') : '';
    teamCtx = { userId: userId, date: dateStr, primary: primaryType || 'OFFICE', secondary: currentSecondary };

    const menu = document.getElementById('teamStatusContextMenu');
    const body = document.getElementById('teamStatusContextBody');
    const title = document.getElementById('teamStatusContextTitle');
    title.textContent = dateStr + ' · ' + (TEAM_STATUS_LABELS[teamCtx.primary] || teamCtx.primary);

    let html = '<div class="font-semibold text-gray-700 dark:text-gray-200 mb-1">2. giriş ekle / düzenle</div>';
    html += '<div class="flex flex-wrap gap-1 mb-2">';
    ['', 'OFFICE', 'REMOTE', 'LEAVE', 'SICK'].forEach(function(sec) {
        if (sec === teamCtx.primary) return;
        const active = (currentSecondary === sec) ? 'bg-violet-600 text-white border-violet-600' : 'border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700';
        html += '<button type="button" data-sec="' + sec + '" class="sec-btn px-2 py-1 rounded border text-xs ' + active + '" onclick="chooseTeamSecondary(\'' + sec + '\')">' + (TEAM_STATUS_LABELS[sec] || 'Yok') + '</button>';
    });
    html += '</div>';

    html += '<div id="teamLeaveTypeRow" class="' + ((currentSecondary === 'LEAVE' || teamCtx.primary === 'LEAVE') ? '' : 'hidden') + ' mb-2">';
    html += '<label class="block text-[11px] text-gray-500 mb-1">İzin türü</label>';
    html += '<select id="teamCtxLeaveType" class="w-full px-2 py-1 text-xs rounded border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700">';
    html += '<option value="">Belirtilmedi</option>';
    Object.keys(TEAM_LEAVE_TYPE_LABELS).forEach(function(key) {
        html += '<option value="' + key + '"' + (currentLeave === key ? ' selected' : '') + '>' + TEAM_LEAVE_TYPE_LABELS[key] + '</option>';
    });
    html += '</select></div>';

    html += '<label class="flex items-center gap-1.5 text-[11px] text-gray-500 mb-2 cursor-pointer">';
    html += '<input type="checkbox" id="teamCtxAllowNonWorkday" class="rounded"> Hafta sonu / tatil gününe izin ver';
    html += '</label>';

    html += '<div class="flex gap-1">';
    html += '<button type="button" class="flex-1 px-2 py-1 rounded bg-blue-600 text-white hover:bg-blue-700" onclick="saveTeamStatusContext()">Kaydet</button>';
    html += '<button type="button" class="px-2 py-1 rounded border border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700" onclick="closeTeamStatusContextMenu()">Kapat</button>';
    html += '</div>';

    body.innerHTML = html;
    menu.classList.remove('hidden');
    menu.style.left = Math.min(e.clientX, window.innerWidth - 260) + 'px';
    menu.style.top = Math.min(e.clientY, window.innerHeight - 300) + 'px';
    return false;
}

function chooseTeamSecondary(sec) {
    teamCtx.secondary = sec;
    const row = document.getElementById('teamLeaveTypeRow');
    if (row) row.classList.toggle('hidden', !(sec === 'LEAVE' || teamCtx.primary === 'LEAVE'));
    const activeColor = 'sec-btn px-2 py-1 rounded border text-xs bg-violet-600 text-white border-violet-600';
    const idleColor = 'sec-btn px-2 py-1 rounded border text-xs border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700';
    Array.prototype.forEach.call(document.querySelectorAll('#teamStatusContextBody .sec-btn'), function(b) {
        b.className = (b.getAttribute('data-sec') === sec) ? activeColor : idleColor;
    });
}

function saveTeamStatusContext() {
    const leaveSel = document.getElementById('teamCtxLeaveType');
    const allowEl = document.getElementById('teamCtxAllowNonWorkday');
    closeTeamStatusContextMenu();
    teamPostStatus(
        teamCtx.userId,
        teamCtx.date,
        teamCtx.primary,
        teamCtx.secondary,
        leaveSel ? leaveSel.value : '',
        allowEl ? allowEl.checked : false
    );
}

document.addEventListener('click', function(e) {
    const menu = document.getElementById('teamStatusContextMenu');
    if (!menu || menu.classList.contains('hidden')) return;
    if (!menu.contains(e.target)) closeTeamStatusContextMenu();
});
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
