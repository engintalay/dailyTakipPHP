<?php
/**
 * Login kayitlari - Koordinator: kendi ekibi + kendisi, Super Admin: tum kullanicilar.
 */
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireLogin();

if (!function_exists('db_pdo_get_login_logs')) {
    flash('error', 'Login kayıtları PostgreSQL backend ile mümkündür.');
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

// Erisim: sadece super admin veya koordinator
if (!$isSuper && !$isCoordinator) {
    flash('error', 'Bu ekranı yalnızca koordinatörler ve süper adminler görüntüleyebilir.');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

$pageTitle = 'Giriş Kayıtları';
$currentPath = 'pages/admin/login-logs.php';

// Kapsam / filtre icin kullanici listesi
$scopeUsers = array(); // id => user
$scopeUserIds = null;   // null = tumu (super admin)

if ($isSuper) {
    foreach (getAllUsers(false) as $u) {
        $scopeUsers[$u['id']] = $u;
    }
    $scopeUserIds = null;
} else {
    // Koordinator: kendi ekibi + kendisi (aktif projeyle sinirli)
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
    // Kendisi
    if (!isset($scopeUsers[$currentUser['id']])) {
        $self = getUserById($currentUser['id']);
        if ($self) $scopeUsers[$self['id']] = $self;
    }
    $ids[] = $currentUser['id'];
    $scopeUserIds = array_values(array_unique($ids));
}

// Filtreler
$today = date('Y-m-d');
$dateFrom = isset($_GET['date_from']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_from']) ? $_GET['date_from'] : date('Y-m-d', strtotime('-7 days'));
$dateTo = isset($_GET['date_to']) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $_GET['date_to']) ? $_GET['date_to'] : $today;
if ($dateFrom > $dateTo) {
    $tmp = $dateFrom;
    $dateFrom = $dateTo;
    $dateTo = $tmp;
}
$filterUserId = isset($_GET['user_id']) ? trim($_GET['user_id']) : '';

// Koordinator baska kullanici secemesin
if (!$isSuper) {
    if ($filterUserId !== '' && !in_array($filterUserId, $scopeUserIds, true)) {
        $filterUserId = '';
    }
} else {
    if ($filterUserId !== '' && !isset($scopeUsers[$filterUserId])) {
        // bilinmeyen id olabilir; yine de filtreye izin veriyoruz ama listede yoksa sorun degil
    }
}

$filters = array(
    'date_from' => $dateFrom,
    'date_to' => $dateTo,
    'limit' => 500,
);
if ($filterUserId !== '') {
    $filters['user_id'] = $filterUserId;
} elseif ($scopeUserIds !== null) {
    $filters['user_ids'] = $scopeUserIds;
}

$logs = array();
$loadError = '';
try {
    $logs = db_pdo_get_login_logs($filters);
} catch (Exception $e) {
    $loadError = $e->getMessage();
    error_log('login logs page: ' . $loadError);
}

// Kullanici dropdown icin sirali liste
$scopeUserList = array_values($scopeUsers);
usort($scopeUserList, function ($a, $b) {
    return strcmp(isset($a['name']) ? $a['name'] : '', isset($b['name']) ? $b['name'] : '');
});

include __DIR__ . '/../../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-center justify-between gap-4">
        <div>
            <h1 class="text-2xl font-bold">Giriş Kayıtları</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                <?php if ($isSuper): ?>
                    Tüm kullanıcıların giriş kayıtları (başarılı/hatalı).
                <?php else: ?>
                    Kendi ekibinizin ve sizin giriş kayıtlarınız (başarılı/hatalı, seçili proje).
                <?php endif; ?>
            </p>
        </div>
    </div>

    <form method="GET" class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
        <div class="grid grid-cols-1 md:grid-cols-4 gap-3 items-end">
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
            <div class="flex gap-2">
                <button type="submit" class="px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg">Filtrele</button>
                <a href="<?php echo APP_URL; ?>pages/admin/login-logs.php" class="px-4 py-2 text-sm font-medium text-gray-700 dark:text-gray-200 bg-gray-100 dark:bg-gray-700 hover:bg-gray-200 dark:hover:bg-gray-600 rounded-lg">Temizle</a>
            </div>
        </div>
    </form>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5">
        <div class="flex items-center justify-between mb-4">
            <h2 class="font-semibold">Kayıtlar</h2>
            <span class="text-xs text-gray-500 dark:text-gray-400"><?php echo count($logs); ?> kayıt (son 500)</span>
        </div>

        <?php if ($loadError !== ''): ?>
        <p class="text-sm text-red-600 dark:text-red-400">Kayıtlar yüklenemedi. Migration uygulanmamış olabilir: <code>migration_login_logs.sql</code></p>
        <?php elseif (empty($logs)): ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Seçilen filtrelerde giriş kaydı bulunamadı.</p>
        <?php else: ?>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-gray-50 dark:bg-gray-700/50">
                    <tr>
                        <th class="text-left p-3 font-medium">Zaman</th>
                        <th class="text-left p-3 font-medium">Kullanıcı</th>
                        <th class="text-left p-3 font-medium">E-posta</th>
                        <th class="text-left p-3 font-medium">IP</th>
                        <th class="text-left p-3 font-medium">Sonuç</th>
                        <th class="text-left p-3 font-medium">Tarayıcı</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($logs as $log): ?>
                    <?php
                        $displayName = !empty($log['user_name']) ? $log['user_name'] : (!empty($log['current_user_name']) ? $log['current_user_name'] : 'Bilinmeyen');
                        $ua = isset($log['user_agent']) ? (string)$log['user_agent'] : '';
                        $uaShort = $ua;
                        if (function_exists('mb_strlen') && function_exists('mb_substr')) {
                            if (mb_strlen($ua, 'UTF-8') > 80) $uaShort = mb_substr($ua, 0, 80, 'UTF-8') . '…';
                        } else {
                            if (strlen($ua) > 80) $uaShort = substr($ua, 0, 80) . '...';
                        }
                        $time = isset($log['created_at']) ? $log['created_at'] : '';
                        $timeFmt = $time;
                        if ($time) {
                            $ts = strtotime($time);
                            if ($ts) $timeFmt = date('d.m.Y H:i:s', $ts);
                        }
                    ?>
                    <?php $ok = !empty($log['success']); ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50">
                        <td class="p-3 whitespace-nowrap"><?php echo escapeHtml($timeFmt); ?></td>
                        <td class="p-3 font-medium"><?php echo escapeHtml($displayName); ?></td>
                        <td class="p-3 text-gray-600 dark:text-gray-300"><?php echo escapeHtml(isset($log['email']) ? $log['email'] : ''); ?></td>
                        <td class="p-3 font-mono text-xs"><?php echo escapeHtml(isset($log['ip_address']) ? $log['ip_address'] : ''); ?></td>
                        <td class="p-3">
                            <?php if ($ok): ?>
                            <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-emerald-100 text-emerald-700 dark:bg-emerald-900/30 dark:text-emerald-400">Başarılı</span>
                            <?php else: ?>
                            <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400">Hatalı</span>
                            <?php endif; ?>
                        </td>
                        <td class="p-3 text-xs text-gray-500 dark:text-gray-400" title="<?php echo escapeHtml($ua); ?>"><?php echo escapeHtml($uaShort); ?></td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>
    </div>
</div>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
