<?php
/**
 * Missing Daily Report - users who did not enter daily notes on required days
 * Excludes: weekends, full-day holidays, LEAVE and SICK statuses.
 * Half-day holidays are counted as required.
 */
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireManagementAccess();
$isAdmin = isAdmin($currentUser);

$pageTitle = 'Eksik Daily Raporu';
$currentPath = 'pages/admin/missing-daily-report.php';

$today = date('Y-m-d');
$startDate = isset($_GET['startDate']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['startDate']) ? $_GET['startDate'] : date('Y-m-01');
$endDate = isset($_GET['endDate']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['endDate']) ? $_GET['endDate'] : $today;

if ($startDate > $endDate) {
    $tmp = $startDate;
    $startDate = $endDate;
    $endDate = $tmp;
}
// Gelecek tarihleri sinirla
if ($endDate > $today) {
    $endDate = $today;
}

$rowsByDate = array();
$userMissing = array();

$users = getAllUsers(true); // aktif proje uyeleri (rol kapsamli)
foreach ($users as $u) {
    $userMissing[$u['id']] = array('user' => $u, 'dates' => array());
}

// Gerekli gunler: hafta ici + tam gun tatil degil (yarim gun tatiller dahil).
$requiredDates = getRequiredDailyDates($startDate, $endDate);
$requiredDayCount = count($requiredDates);

// Notlar ve durumlar
$notes = getDailyNotes(array('start_date' => $startDate, 'end_date' => $endDate));
$statuses = getDailyStatuses(array('start_date' => $startDate, 'end_date' => $endDate));

$notesByUserDate = array();
foreach ($notes as $n) {
    $uid = $n['user_id'];
    $d = substr($n['date'], 0, 10);
    if (!isset($notesByUserDate[$uid])) $notesByUserDate[$uid] = array();
    $notesByUserDate[$uid][$d] = true;
}

$exemptByUserDate = array(); // LEAVE veya SICK
foreach ($statuses as $s) {
    $type = isset($s['type']) ? $s['type'] : '';
    if ($type === STATUS_LEAVE || $type === STATUS_SICK) {
        $uid = $s['user_id'];
        $d = substr($s['date'], 0, 10);
        if (!isset($exemptByUserDate[$uid])) $exemptByUserDate[$uid] = array();
        $exemptByUserDate[$uid][$d] = $type;
    }
}

// Gerekli gunleri tara
foreach ($requiredDates as $dateStr) {
    $missing = array();
    foreach ($users as $u) {
        $uid = $u['id'];
        $hasNote = isset($notesByUserDate[$uid][$dateStr]);
        $isExempt = isset($exemptByUserDate[$uid][$dateStr]);
        if (!$hasNote && !$isExempt) {
            $missing[] = $u;
            $userMissing[$uid]['dates'][] = $dateStr;
        }
    }
    $rowsByDate[] = array(
        'date' => $dateStr,
        'missing' => $missing,
        'missing_count' => count($missing),
    );
}

// Kullanici ozetini sadece eksigi olanlarla sinirla
$userMissingRows = array();
foreach ($userMissing as $uid => $info) {
    if (!empty($info['dates'])) {
        $userMissingRows[] = $info;
    }
}
usort($userMissingRows, function($a, $b) {
    $ca = count($a['dates']);
    $cb = count($b['dates']);
    if ($ca !== $cb) return $cb - $ca;
    return strcmp($a['user']['name'], $b['user']['name']);
});

$totalMissingEntries = 0;
foreach ($rowsByDate as $r) $totalMissingEntries += $r['missing_count'];
$daysWithMissing = 0;
foreach ($rowsByDate as $r) { if ($r['missing_count'] > 0) $daysWithMissing++; }

include __DIR__ . '/../../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-bold">Eksik Daily Raporu</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                Daily girilmesi gereken günlerde (hafta içi, tam gün tatil değil) not girmeyen aktif proje üyeleri.
                İzin (LEAVE) ve hastalık (SICK) günleri hariçtir; yarım gün tatiller dahildir.
            </p>
        </div>
        <a href="<?php echo APP_URL; ?>pages/reports.php" class="text-sm text-blue-600 hover:underline">← Raporlar</a>
    </div>

    <form method="GET" class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4 flex flex-wrap items-end gap-3">
        <div>
            <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Başlangıç</label>
            <input type="date" name="startDate" value="<?php echo escapeHtml($startDate); ?>"
                   class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
        </div>
        <div>
            <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Bitiş</label>
            <input type="date" name="endDate" value="<?php echo escapeHtml($endDate); ?>"
                   class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
        </div>
        <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">Raporla</button>
        <a href="<?php echo APP_URL; ?>pages/admin/missing-daily-report.php?startDate=<?php echo date('Y-m-01'); ?>&endDate=<?php echo $today; ?>"
           class="px-3 py-2 text-sm rounded-lg border border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700">Bu Ay</a>
        <a href="<?php echo APP_URL; ?>pages/admin/missing-daily-report.php?startDate=<?php echo date('Y-m-d', strtotime('-6 days')); ?>&endDate=<?php echo $today; ?>"
           class="px-3 py-2 text-sm rounded-lg border border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-700">Son 7 Gün</a>
    </form>

    <div class="grid grid-cols-2 md:grid-cols-4 gap-3">
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
            <div class="text-xs text-gray-500 dark:text-gray-400">Gerekli Gün</div>
            <div class="text-2xl font-bold"><?php echo $requiredDayCount; ?></div>
        </div>
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
            <div class="text-xs text-gray-500 dark:text-gray-400">Aktif Üye</div>
            <div class="text-2xl font-bold"><?php echo count($users); ?></div>
        </div>
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
            <div class="text-xs text-gray-500 dark:text-gray-400">Eksik Kaydı Olan Gün</div>
            <div class="text-2xl font-bold <?php echo $daysWithMissing > 0 ? 'text-red-600 dark:text-red-400' : 'text-emerald-600'; ?>"><?php echo $daysWithMissing; ?></div>
        </div>
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
            <div class="text-xs text-gray-500 dark:text-gray-400">Toplam Eksik Kayıt</div>
            <div class="text-2xl font-bold <?php echo $totalMissingEntries > 0 ? 'text-red-600 dark:text-red-400' : 'text-emerald-600'; ?>"><?php echo $totalMissingEntries; ?></div>
        </div>
    </div>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl overflow-hidden">
        <div class="px-4 py-3 border-b border-gray-200 dark:border-gray-700">
            <h2 class="font-semibold">Kullanıcı Bazlı Özet</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-gray-50 dark:bg-gray-700/50">
                    <tr>
                        <th class="text-left p-3 font-medium">Kullanıcı</th>
                        <th class="text-left p-3 font-medium">Eksik Gün</th>
                        <th class="text-left p-3 font-medium">Tarihler</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (empty($userMissingRows)): ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700">
                        <td colspan="3" class="p-6 text-center text-emerald-600 dark:text-emerald-400">Seçilen aralıkta eksik daily kaydı yok.</td>
                    </tr>
                    <?php else: ?>
                    <?php foreach ($userMissingRows as $row): ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700 align-top">
                        <td class="p-3 font-medium"><?php echo escapeHtml($row['user']['name']); ?></td>
                        <td class="p-3">
                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400">
                                <?php echo count($row['dates']); ?>
                            </span>
                        </td>
                        <td class="p-3 text-xs text-gray-600 dark:text-gray-300">
                            <?php if ($isAdmin): ?>
                                <div class="flex flex-wrap gap-1.5">
                                    <?php foreach ($row['dates'] as $d): ?>
                                    <a href="<?php echo escapeHtml(APP_URL . 'pages/daily.php?addDate=' . $d . '&userId=' . $row['user']['id']); ?>"
                                       title="<?php echo escapeHtml(formatDateShort($d)); ?> gününe not ekle"
                                       class="inline-flex items-center gap-0.5 px-2 py-0.5 rounded-md bg-blue-50 dark:bg-blue-900/30 text-blue-700 dark:text-blue-300 hover:bg-blue-100 dark:hover:bg-blue-900/50">
                                        + <?php echo escapeHtml(formatDateShort($d)); ?>
                                    </a>
                                    <?php endforeach; ?>
                                </div>
                            <?php else: ?>
                                <?php
                                $labels = array();
                                foreach ($row['dates'] as $d) {
                                    $labels[] = formatDateShort($d);
                                }
                                echo escapeHtml(implode(', ', $labels));
                                ?>
                            <?php endif; ?>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl overflow-hidden">
        <div class="px-4 py-3 border-b border-gray-200 dark:border-gray-700">
            <h2 class="font-semibold">Gün Bazlı Detay</h2>
        </div>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-gray-50 dark:bg-gray-700/50">
                    <tr>
                        <th class="text-left p-3 font-medium">Tarih</th>
                        <th class="text-left p-3 font-medium">Eksik Sayısı</th>
                        <th class="text-left p-3 font-medium">Eksik Kullanıcılar</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (empty($rowsByDate)): ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700">
                        <td colspan="3" class="p-6 text-center text-sm text-gray-500 dark:text-gray-400">Seçilen aralıkta raporlanacak iş günü yok.</td>
                    </tr>
                    <?php else: ?>
                    <?php foreach (array_reverse($rowsByDate) as $r): ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700 align-top <?php echo $r['missing_count'] > 0 ? '' : 'opacity-70'; ?>">
                        <td class="p-3 whitespace-nowrap">
                            <div class="font-medium"><?php echo escapeHtml(formatDateShort($r['date'])); ?></div>
                            <div class="text-xs text-gray-500 dark:text-gray-400"><?php echo escapeHtml(getWeekdayShort($r['date'])); ?></div>
                        </td>
                        <td class="p-3">
                            <?php if ($r['missing_count'] > 0): ?>
                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400"><?php echo $r['missing_count']; ?></span>
                            <?php else: ?>
                            <span class="inline-flex items-center px-2 py-0.5 rounded-full text-xs font-medium bg-emerald-100 text-emerald-700 dark:bg-emerald-900/30 dark:text-emerald-400">0</span>
                            <?php endif; ?>
                        </td>
                        <td class="p-3">
                            <?php if ($r['missing_count'] > 0): ?>
                                <div class="flex flex-wrap gap-1.5">
                                    <?php foreach ($r['missing'] as $u): ?>
                                        <?php if ($isAdmin): ?>
                                        <a href="<?php echo escapeHtml(APP_URL . 'pages/daily.php?addDate=' . $r['date'] . '&userId=' . $u['id']); ?>"
                                           title="<?php echo escapeHtml($u['name'] . ' için ' . formatDateShort($r['date']) . ' gününe not ekle'); ?>"
                                           class="inline-flex items-center gap-1 px-2 py-0.5 rounded bg-blue-50 dark:bg-blue-900/30 text-blue-700 dark:text-blue-300 hover:bg-blue-100 dark:hover:bg-blue-900/50 text-xs">
                                            + <?php echo escapeHtml($u['name']); ?>
                                        </a>
                                        <?php else: ?>
                                        <span class="inline-flex items-center px-2 py-0.5 rounded bg-gray-100 dark:bg-gray-700 text-xs"><?php echo escapeHtml($u['name']); ?></span>
                                        <?php endif; ?>
                                    <?php endforeach; ?>
                                </div>
                            <?php else: ?>
                                <span class="text-xs text-gray-500 dark:text-gray-400">Eksik yok</span>
                            <?php endif; ?>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                    <?php endif; ?>
                </tbody>
            </table>
        </div>
    </div>

    <p class="text-xs text-gray-500 dark:text-gray-400">
        Not: Rapor aktif proje üyelerine göre hesaplanır. Hafta sonları ve tam gün tatiller hariç tutulur. Yarım gün tatiller dahil edilir. LEAVE/SICK durum girilmiş günler eksik sayılmaz.
    </p>
    <?php if ($isAdmin): ?>
    <p class="text-xs text-blue-600 dark:text-blue-400">
        İpucu: Kullanıcı/gün üzerindeki <strong>+</strong> bağlantısına tıklayarak ilgili güne doğrudan not ekleyebilirsiniz.
    </p>
    <?php endif; ?>
</div>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
