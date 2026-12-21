<?php
/**
 * Islem kayitlari - Koordinator: kendi ekibi + kendisi, Super Admin: tum kullanicilar.
 */
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireLogin();

if (!function_exists('db_pdo_get_activity_logs')) {
    flash('error', 'İşlem kayıtları PostgreSQL backend ile mümkündür.');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

$activeProjectId = isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : 0;
$isSuper = isSuperAdmin($currentUser);

// Aktif projede koordinator mu?
$isCoordinator = false;
if (!$isSuper && $activeProjectId > 0 && function_exists('db_pdo_fetch')) {
    $row = db_pdo_fetch(
        "SELECT 1 AS ok FROM project_members WHERE project_id = ? AND user_id = ? AND role = 'COORDINATOR'",
        array($activeProjectId, $currentUser['id'])
    );
    $isCoordinator = (bool)$row;
}

if (!$isSuper && !$isCoordinator) {
    flash('error', 'Bu ekranı yalnızca koordinatörler ve süper adminler görüntüleyebilir.');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

$pageTitle = 'İşlem Kayıtları';
$currentPath = 'pages/admin/activity-logs.php';

// Kapsam
$scopeUsers = array();
$scopeUserIds = null;

if ($isSuper) {
    foreach (getAllUsers(false) as $u) {
        $scopeUsers[$u['id']] = $u;
    }
    $scopeUserIds = null;
} else {
    $projectMemberIds = array();
    $rows = db_pdo_fetchAll(
        "SELECT user_id FROM project_members WHERE project_id = ?",
        array($activeProjectId)
    );
    foreach ($rows as $r) {
        $projectMemberIds[$r['user_id']] = true;
    }

    $team = function_exists('db_pdo_get_coordinator_team') ? db_pdo_get_coordinator_team($currentUser['id']) : array();
    $ids = array();
    foreach ($team as $t) {
        if (isset($projectMemberIds[$t['id']])) {
            $ids[] = $t['id'];
            $scopeUsers[$t['id']] = $t;
        }
    }
    if (!isset($scopeUsers[$currentUser['id']])) {
        $self = getUserById($currentUser['id']);
        if ($self) $scopeUsers[$self['id']] = $self;
    }
    $ids[] = $currentUser['id'];
    $scopeUserIds = array_values(array_unique($ids));
}

// Filtreler
$today = date('Y-m-d');
$dateFrom = isset($_GET['date_from']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_from']) ? $_GET['date_from'] : $today;
$dateTo = isset($_GET['date_to']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_to']) ? $_GET['date_to'] : $today;
if ($dateFrom > $dateTo) { $tmp = $dateFrom; $dateFrom = $dateTo; $dateTo = $tmp; }
$filterUserId = isset($_GET['user_id']) ? trim($_GET['user_id']) : '';
$filterAction = isset($_GET['action_name']) ? trim($_GET['action_name']) : '';
$filterQ = isset($_GET['q']) ? trim($_GET['q']) : '';

if (!$isSuper) {
    if ($filterUserId !== '' && !in_array($filterUserId, $scopeUserIds, true)) $filterUserId = '';
}

$filters = array(
    'date_from' => $dateFrom,
    'date_to' => $dateTo,
    'limit' => 500,
);
if ($filterUserId !== '') $filters['user_id'] = $filterUserId;
elseif ($scopeUserIds !== null) $filters['user_ids'] = $scopeUserIds;
if ($filterAction !== '') $filters['action'] = $filterAction;
if ($filterQ !== '') $filters['q'] = $filterQ;

$logs = array();
$loadError = '';
try {
    $logs = db_pdo_get_activity_logs($filters);
} catch (Exception $e) {
    $loadError = $e->getMessage();
    error_log('activity logs page: ' . $loadError);
}

$scopeUserList = array_values($scopeUsers);
usort($scopeUserList, function ($a, $b) {
    return strcmp(isset($a['name']) ? $a['name'] : '', isset($b['name']) ? $b['name'] : '');
});

include __DIR__ . '/../../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-bold">İşlem Kayıtları</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                <?php if ($isSuper): ?>
                    Tüm kullanıcıların işlem kayıtları.
                <?php else: ?>
                    Kendi ekibinizin ve sizin işlem kayıtlarınız (seçili proje).
                <?php endif; ?>
            </p>
        </div>
    </div>

    <form method="GET" class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
        <div class="grid grid-cols-1 md:grid-cols-6 gap-3 items-end">
            <div>
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Başlangıç</label>
                <input type="date" name="date_from" value="<?php echo escapeHtml($dateFrom); ?>"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 px-3 py-2">
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Bitiş</label>
                <input type="date" name="date_to" value="<?php echo escapeHtml($dateTo); ?>"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 px-3 py-2">
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Kullanıcı</label>
                <select name="user_id" class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 px-3 py-2">
                    <option value="">Tümü</option>
                    <?php foreach ($scopeUserList as $u): ?>
                    <option value="<?php echo escapeHtml($u['id']); ?>" <?php echo $filterUserId === $u['id'] ? 'selected' : ''; ?>>
                        <?php echo escapeHtml($u['name'] . ' (' . $u['email'] . ')'); ?>
                    </option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Aksiyon</label>
                <input type="text" name="action_name" value="<?php echo escapeHtml($filterAction); ?>" placeholder="örn. post.todos.update"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 px-3 py-2">
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Ara</label>
                <input type="text" name="q" value="<?php echo escapeHtml($filterQ); ?>" placeholder="path / detay / kullanıcı"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 px-3 py-2">
            </div>
            <div class="flex gap-2">
                <button type="submit" class="px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg">Filtrele</button>
                <a href="<?php echo APP_URL; ?>pages/admin/activity-logs.php" class="px-4 py-2 text-sm font-medium text-gray-700 dark:text-gray-200 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 rounded-lg">Temizle</a>
            </div>
        </div>
    </form>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5">
        <div class="flex items-center justify-between mb-4">
            <h2 class="font-semibold">Kayıtlar</h2>
            <span class="text-xs text-gray-500 dark:text-gray-400"><?php echo count($logs); ?> kayıt (son 500)</span>
        </div>

        <?php if ($loadError !== ''): ?>
        <p class="text-sm text-red-600 dark:text-red-400">Kayıtlar yüklenemedi. Migration uygulanmamış olabilir: <code>migration_activity_logs.sql</code></p>
        <?php elseif (empty($logs)): ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Seçilen filtrelerde kayıt bulunamadı.</p>
        <?php else: ?>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-gray-50 dark:bg-gray-700/50">
                    <tr>
                        <th class="text-left p-3 font-medium">Zaman</th>
                        <th class="text-left p-3 font-medium">Kullanıcı</th>
                        <th class="text-left p-3 font-medium">IP</th>
                        <th class="text-left p-3 font-medium">İşlem</th>
                        <th class="text-left p-3 font-medium">Yol / Proje</th>
                        <th class="text-left p-3 font-medium">Detay</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($logs as $log): ?>
                    <?php
                        $time = isset($log['created_at']) ? $log['created_at'] : '';
                        $timeFmt = $time;
                        if ($time) { $ts = strtotime($time); if ($ts) $timeFmt = date('d.m.Y H:i:s', $ts); }
                        $name = !empty($log['user_name']) ? $log['user_name'] : '(anonim/sistem)';
                        $details = isset($log['details']) ? (string)$log['details'] : '';
                        $detailsShort = $details;
                        if (function_exists('mb_strlen') && function_exists('mb_substr')) {
                            if (mb_strlen($details, 'UTF-8') > 140) $detailsShort = mb_substr($details, 0, 140, 'UTF-8') . '…';
                        } else {
                            if (strlen($details) > 140) $detailsShort = substr($details, 0, 140) . '...';
                        }
                        $path = isset($log['path']) ? (string)$log['path'] : '';
                        $pathShort = $path;
                        if (strlen($pathShort) > 80) $pathShort = substr($pathShort, 0, 80) . '...';
                    ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700 align-top hover:bg-gray-50 dark:hover:bg-gray-700/50">
                        <td class="p-3 whitespace-nowrap text-xs"><?php echo escapeHtml($timeFmt); ?></td>
                        <td class="p-3">
                            <div class="font-medium"><?php echo escapeHtml($name); ?></div>
                            <div class="text-xs text-gray-500 dark:text-gray-400"><?php echo escapeHtml(isset($log['user_email']) ? $log['user_email'] : ''); ?></div>
                            <div class="text-xs text-gray-400"><?php echo escapeHtml(isset($log['user_role']) ? $log['user_role'] : ''); ?></div>
                        </td>
                        <td class="p-3 font-mono text-xs whitespace-nowrap"><?php echo escapeHtml(isset($log['ip_address']) ? $log['ip_address'] : ''); ?></td>
                        <td class="p-3">
                            <div class="text-xs font-mono"><?php echo escapeHtml(isset($log['method']) ? $log['method'] : ''); ?></div>
                            <div class="text-xs"><?php echo escapeHtml(isset($log['action']) ? $log['action'] : ''); ?></div>
                        </td>
                        <td class="p-3 text-xs font-mono" title="<?php echo escapeHtml($path); ?>">
                            <div><?php echo escapeHtml($pathShort); ?></div>
                            <?php if (!empty($log['project_name'])): ?>
                            <div class="text-[11px] text-gray-400 mt-1"><?php echo escapeHtml($log['project_name']); ?></div>
                            <?php endif; ?>
                        </td>
                        <td class="p-3 text-xs text-gray-600 dark:text-gray-300">
                            <details>
                                <summary class="cursor-pointer select-none text-gray-500 dark:text-gray-400 hover:text-gray-700 dark:hover:text-gray-200">Göster</summary>
                                <pre class="mt-2 whitespace-pre-wrap break-all text-[11px] bg-gray-50 dark:bg-gray-900/40 border border-gray-200 dark:border-gray-700 rounded p-2 max-h-64 overflow-auto"><?php echo escapeHtml($details); ?></pre>
                            </details>
                            <div class="mt-1 text-gray-400"><?php echo escapeHtml($detailsShort); ?></div>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>
    </div>
</div>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
