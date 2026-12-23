<?php
/**
 * Header/Layout template
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/config.php';

$user = getCurrentUser();
$impersonated = isImpersonating();
$impersonatedUser = $impersonated ? getImpersonatedUser() : null;
$effectiveUser = getEffectiveUser();
$isAdmin = isAdmin($user);
$isSuperAdmin = isSuperAdmin($user);
$canViewManagement = canViewManagement($user);
$csrfToken = generateCsrfToken();

// KOORDINATOR: ekip yonetimi ekrani linki (en az bir projede koordinator)
$showTeamManagement = !$isSuperAdmin
    && $user
    && function_exists('getCoordinatorProjects')
    && !empty(getCoordinatorProjects($user['id']));

// Super Admin'e gecici yukseltme (koordinator / proje yoneticisi)
$canElevateSuperAdmin = function_exists('canElevateToSuperAdmin') && canElevateToSuperAdmin($user);
$isElevatedSuperAdmin = function_exists('isElevatedSuperAdmin') && isElevatedSuperAdmin();
$elevatedFromName = isset($_SESSION['elevated_from_name']) ? $_SESSION['elevated_from_name'] : '';
$elevatedFromRole = isset($_SESSION['elevated_from_role']) ? $_SESSION['elevated_from_role'] : '';

// Kullanıcının son 7 günde (bugün hariç) eksik daily günleri.
// Hafta sonu, tam gün tatil, İZİN/HASTA günleri hariç; yarım gün tatiller dahil.
$missingDailyDates = array();
if ($effectiveUser && !empty($effectiveUser['id']) && function_exists('getMissingDailyDates')) {
    try {
        $missingDailyDates = getMissingDailyDates(
            $effectiveUser['id'],
            date('Y-m-d', strtotime('-6 days')),
            date('Y-m-d', strtotime('-1 day'))
        );
    } catch (Exception $e) {
        // DB hatası sayfayı bozmasın; uyarı gizlenir.
        $missingDailyDates = array();
    }
}

// Active project selector (PostgreSQL backend, multi-project)
$accessibleProjects = function_exists('getAccessibleProjects') ? getAccessibleProjects() : array();
$activeProjectId = isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : 0;
$activeProjectName = '';
foreach ($accessibleProjects as $p) {
    if ((int)$p['id'] === $activeProjectId) {
        $activeProjectName = $p['name'];
        break;
    }
}
$showProjectSelector = count($accessibleProjects) > 1;

$pageTitle = isset($pageTitle) ? $pageTitle . ' - ' . APP_NAME : APP_NAME;
$currentPath = $_SERVER['REQUEST_URI'];

// SUPER_ADMIN only has access to project & user management screens
if ($isSuperAdmin) {
    $superAllowed = array('admin/projects.php', 'admin/users.php', 'admin/login-logs.php', 'profile.php');
    $superAllowedOk = false;
    foreach ($superAllowed as $allowed) {
        if (strpos($currentPath, $allowed) !== false) {
            $superAllowedOk = true;
            break;
        }
    }
    if (!$superAllowedOk) {
        header('Location: ' . APP_URL . 'pages/admin/projects.php');
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="tr" class="h-full">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title><?php echo escapeHtml($pageTitle); ?></title>
    <meta name="description" content="<?php echo escapeHtml(APP_DESCRIPTION); ?>">
    <link rel="icon" type="image/svg+xml" href="<?php echo APP_URL; ?>assets/favicon.svg?v=<?php echo APP_VERSION; ?>">
    <link rel="shortcut icon" type="image/svg+xml" href="<?php echo APP_URL; ?>assets/favicon.svg?v=<?php echo APP_VERSION; ?>">

    <!-- Tailwind CSS via CDN (class-based dark mode) -->
    <script src="https://cdn.tailwindcss.com"></script>
    <script>
        tailwind.config = { darkMode: 'class' }
    </script>

    <!-- Custom CSS -->
    <link href="<?php echo APP_URL; ?>assets/css/app.css" rel="stylesheet">

    <!-- Alpine.js for interactivity -->
    <script defer src="https://cdn.jsdelivr.net/npm/alpinejs@3.13.3/dist/cdn.min.js"></script>

    <script>
        window.APP_URL = '<?php echo APP_URL; ?>';
        window.CSRF_TOKEN = '<?php echo $csrfToken; ?>';
        window.IS_ADMIN = <?php echo $isAdmin ? 'true' : 'false'; ?>;
        window.USER_ID = '<?php echo $effectiveUser ? $effectiveUser['id'] : ''; ?>';
        window.USER_NAME = '<?php echo $effectiveUser ? escapeHtml($effectiveUser['name']) : ''; ?>';
        window.USER_ROLE = '<?php echo $effectiveUser ? $effectiveUser['role'] : ''; ?>';

        // Dark mode initialization
        (function() {
            var saved = localStorage.getItem('dailyTakip-dark');
            if (saved === 'true' || (saved === null && window.matchMedia('(prefers-color-scheme: dark)').matches)) {
                document.documentElement.classList.add('dark');
            }
        })();
    </script>
</head>
<body class="h-full bg-gray-50 dark:bg-gray-900 flex flex-col">
    <?php if (isLoggedIn()): ?>
    <div class="flex min-h-screen">
        <!-- Sidebar -->
        <aside class="w-64 bg-white dark:bg-gray-800 border-r border-gray-200 dark:border-gray-700 flex flex-col h-screen fixed left-0 top-0 z-30 hidden lg:flex print:hidden">
            <!-- Logo -->
            <div class="p-5 border-b border-gray-200 dark:border-gray-700">
                <a href="<?php echo APP_URL; ?>index.php" class="text-xl font-bold text-gray-900 dark:text-white">
                    dailyTakip
                </a>
                <p class="text-xs text-gray-500 dark:text-gray-400 mt-0.5">Ekip Takip Sistemi</p>
                <?php if ($showProjectSelector): ?>
                <form method="POST" action="<?php echo APP_URL; ?>api/switch-project.php" class="mt-3">
                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Proje</label>
                    <select name="project_id" onchange="this.form.submit()"
                            class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-2 py-1.5 focus:ring-2 focus:ring-blue-500">
                        <?php foreach ($accessibleProjects as $p): ?>
                        <option value="<?php echo (int)$p['id']; ?>" <?php echo ((int)$p['id'] === $activeProjectId) ? 'selected' : ''; ?>>
                            <?php echo escapeHtml($p['name']); ?>
                        </option>
                        <?php endforeach; ?>
                    </select>
                </form>
                <?php elseif ($activeProjectName !== ''): ?>
                <p class="mt-3 text-xs font-medium text-gray-500 dark:text-gray-400">
                    Proje: <span class="text-gray-800 dark:text-gray-200"><?php echo escapeHtml($activeProjectName); ?></span>
                </p>
                <?php endif; ?>
            </div>

            <!-- Navigation -->
            <?php
                $mgmtTeamActiveNav = (strpos($currentPath, 'admin/team.php') !== false)
                    || (strpos($currentPath, 'admin/login-logs.php') !== false)
                    || (strpos($currentPath, 'admin/activity-logs.php') !== false)
                    || (strpos($currentPath, 'admin/evaluations.php') !== false)
                    || (strpos($currentPath, 'admin/evaluation-criteria.php') !== false)
                    || (strpos($currentPath, 'admin/evaluation-detail.php') !== false)
                    || (strpos($currentPath, 'missing-daily-report.php') !== false)
                    || (strpos($currentPath, 'daily-summary.php') !== false)
                    || (strpos($currentPath, 'status-report.php') !== false);
                $mgmtOtherActiveNav = (strpos($currentPath, 'admin/projects.php') !== false)
                    || (strpos($currentPath, 'admin/users.php') !== false)
                    || (strpos($currentPath, 'admin/holidays.php') !== false)
                    || (strpos($currentPath, 'admin/jira-tasks.php') !== false)
                    || (strpos($currentPath, 'reports.php') !== false && strpos($currentPath, 'status-report.php') === false && strpos($currentPath, 'missing-daily-report.php') === false);
                $mainActiveNav = (!$isSuperAdmin && (
                    parse_url($currentPath, PHP_URL_PATH) === rtrim(parse_url(APP_URL, PHP_URL_PATH), '/') . '/'
                    || parse_url($currentPath, PHP_URL_PATH) === rtrim(parse_url(APP_URL, PHP_URL_PATH), '/') . '/index.php'
                    || basename(parse_url($currentPath, PHP_URL_PATH)) === 'daily.php'
                    || strpos($currentPath, 'todos.php') !== false
                    || basename(parse_url($currentPath, PHP_URL_PATH)) === 'status.php'
                    || strpos($currentPath, 'team-status.php') !== false
                    || strpos($currentPath, 'oncall.php') !== false
                    || strpos($currentPath, 'attendance.php') !== false
                    || strpos($currentPath, 'search.php') !== false
                )) || (strpos($currentPath, 'support') !== false);
            ?>
            <nav class="flex-1 p-3 space-y-1 overflow-y-auto" x-data="{ openMain: <?php echo $mainActiveNav ? 'true' : 'false'; ?>, openTeam: <?php echo $mgmtTeamActiveNav ? 'true' : 'false'; ?>, openOther: <?php echo $mgmtOtherActiveNav ? 'true' : 'false'; ?> }">
                <?php
                    $pathOnly = parse_url($currentPath, PHP_URL_PATH);
                    $appBase = rtrim(parse_url(APP_URL, PHP_URL_PATH), '/');
                    $mainActive = (!$isSuperAdmin && (
                        $pathOnly === $appBase . '/' || $pathOnly === $appBase . '/index.php'
                        || basename($pathOnly) === 'daily.php'
                        || strpos($currentPath, 'todos.php') !== false
                        || basename($pathOnly) === 'status.php'
                        || strpos($currentPath, 'team-status.php') !== false
                        || strpos($currentPath, 'oncall.php') !== false
                        || strpos($currentPath, 'attendance.php') !== false
                        || strpos($currentPath, 'search.php') !== false
                    )) || (strpos($currentPath, 'support') !== false);
                ?>
                <div class="space-y-1">
                    <button type="button" @click="openMain = !openMain; if (openMain) { openTeam = false; openOther = false; }"
                            class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors">
                        <span class="flex items-center gap-2"><span class="text-base">🧭</span> Ana Seçenekler</span>
                        <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openMain ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                    </button>
                    <div x-show="openMain" x-cloak class="pl-2 space-y-1">
                        <?php if (!$isSuperAdmin): ?>
                        <a href="<?php echo APP_URL; ?>index.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'index.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📊</span> Dashboard
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/daily.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo basename(parse_url($currentPath, PHP_URL_PATH)) === 'daily.php' ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                             <span class="text-base">📝</span> Daily Notlar
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/todos.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'todos.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">✅</span> Todo İşler
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/status.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo basename(parse_url($currentPath, PHP_URL_PATH)) === 'status.php' ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📍</span> Durum Takibi
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/team-status.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'team-status.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📅</span> Ekip Takvimi
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/oncall.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'oncall.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🔔</span> Nöbet Takvimi
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/attendance.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'attendance.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">✅</span> Katılım
                        </a>

                        <a href="<?php echo APP_URL; ?>pages/search.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'search.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🔍</span> Arama
                        </a>
                        <?php endif; // !isSuperAdmin ?>

                        <a href="<?php echo APP_URL; ?>pages/support.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'support') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🛟</span> Destek &amp; Talep
                        </a>
                    </div>
                </div>

                <?php if ($isSuperAdmin || $canViewManagement): ?>
                <?php
                    $mgmtTeamActive = (strpos($currentPath, 'admin/team.php') !== false)
                        || (strpos($currentPath, 'admin/login-logs.php') !== false)
                        || (strpos($currentPath, 'admin/activity-logs.php') !== false)
                        || (strpos($currentPath, 'admin/evaluations.php') !== false)
                        || (strpos($currentPath, 'admin/evaluation-criteria.php') !== false)
                        || (strpos($currentPath, 'admin/evaluation-detail.php') !== false)
                        || (strpos($currentPath, 'missing-daily-report.php') !== false)
                        || (strpos($currentPath, 'daily-summary.php') !== false)
                        || (strpos($currentPath, 'status-report.php') !== false);
                    $mgmtOtherActive = (strpos($currentPath, 'admin/projects.php') !== false)
                        || (strpos($currentPath, 'admin/users.php') !== false)
                        || (strpos($currentPath, 'admin/holidays.php') !== false)
                        || (strpos($currentPath, 'admin/jira-tasks.php') !== false)
                        || (strpos($currentPath, 'reports.php') !== false && strpos($currentPath, 'status-report.php') === false && strpos($currentPath, 'missing-daily-report.php') === false);
                ?>
                <div class="pt-3 pb-1">
                    <p class="px-3 text-xs font-semibold uppercase text-gray-400 dark:text-gray-500">Yönetim</p>
                </div>

                <div class="space-y-1">
                    <button type="button" @click="openTeam = !openTeam; if (openTeam) { openMain = false; openOther = false; }"
                            class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors">
                        <span class="flex items-center gap-2"><span class="text-base">👥</span> Ekip &amp; İzleme</span>
                        <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openTeam ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                    </button>
                    <div x-show="openTeam" x-cloak class="pl-2 space-y-1">
                        <?php if ($showTeamManagement): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/team.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/team.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">👥</span> Ekip Yönetimi
                        </a>
                        <?php endif; ?>
                        <?php if ($isSuperAdmin || $showTeamManagement): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/login-logs.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/login-logs.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🕘</span> Giriş Kayıtları
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/activity-logs.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/activity-logs.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📜</span> İşlem Kayıtları
                        </a>
                        <?php endif; ?>
                        <?php if ($canViewManagement && !$isSuperAdmin): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/evaluations.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/evaluations.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📝</span> Personel Değerlendirme
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/evaluation-criteria.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/evaluation-criteria.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📋</span> Kriter Yönetimi
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/evaluation-detail.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/evaluation-detail.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📈</span> Personel Değerlendirme Raporu
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/missing-daily-report.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'missing-daily-report.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">⚠️</span> Eksik Daily Raporu
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/daily-summary.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'daily-summary.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📚</span> Günlük Özet
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/status-report.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'status-report.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📌</span> Durum Raporu
                        </a>
                        <?php endif; ?>
                    </div>

                    <button type="button" @click="openOther = !openOther; if (openOther) { openMain = false; openTeam = false; }"
                            class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors">
                        <span class="flex items-center gap-2"><span class="text-base">⚙️</span> Diğer Yönetim</span>
                        <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openOther ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                    </button>
                    <div x-show="openOther" x-cloak class="pl-2 space-y-1">
                        <?php if ($isSuperAdmin && function_exists('db_pdo_get_all_projects')): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/projects.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/projects.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📁</span> Proje Yönetimi
                        </a>
                        <?php endif; ?>
                        <?php if ($isSuperAdmin): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/users.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/users.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">👤</span> Kullanıcılar
                        </a>
                        <?php endif; ?>
                        <?php if ($canViewManagement && !$isSuperAdmin): ?>
                        <a href="<?php echo APP_URL; ?>pages/admin/holidays.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/holidays.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🎉</span> Tatiller
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/admin/jira-tasks.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'admin/jira-tasks.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">🔗</span> Jira İşleri
                        </a>
                        <a href="<?php echo APP_URL; ?>pages/reports.php"
                           class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm transition-colors <?php echo strpos($currentPath, 'reports.php') !== false && strpos($currentPath, 'status-report.php') === false && strpos($currentPath, 'missing-daily-report.php') === false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>">
                            <span class="text-base">📊</span> Raporlar
                        </a>
                        <?php endif; ?>
                    </div>
                </div>
                <?php endif; ?>
            </nav>

            <!-- User section -->
            <div class="p-3 border-t border-gray-200 dark:border-gray-700 space-y-1">
                <button onclick="toggleDarkMode()" class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-gray-500 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors mb-1">
                    <span id="darkModeIcon" class="text-base">🌙</span>
                    <span id="darkModeLabel">Karanlık Mod</span>
                </button>

                <a href="<?php echo APP_URL; ?>pages/profile.php"
                   class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors">
                    <?php echo getUserAvatar($effectiveUser['name'], 'w-7 h-7'); ?>
                    <div class="flex-1 min-w-0">
                        <p class="text-sm font-medium truncate"><?php echo escapeHtml($effectiveUser['name']); ?></p>
                    <p class="text-xs text-gray-500 dark:text-gray-400 truncate"><?php echo escapeHtml(getRoleLabel($effectiveUser['role'])); ?></p>
                    </div>
                </a>

                <?php if ($canElevateSuperAdmin): ?>
                <button type="button" onclick="openSuperAdminModal()"
                        class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-purple-700 dark:text-purple-300 hover:bg-purple-50 dark:hover:bg-purple-900/20 transition-colors">
                    <span class="text-base">🔐</span> Super Admin Girişi
                </button>
                <?php endif; ?>

                <?php if ($isElevatedSuperAdmin): ?>
                <div class="px-3 py-2 bg-purple-50 dark:bg-purple-900/20 border border-purple-200 dark:border-purple-800 rounded-lg">
                    <p class="text-xs text-purple-800 dark:text-purple-300 flex items-center gap-1">
                        <span>🔐</span> Super Admin modundasınız
                    </p>
                    <p class="text-xs text-purple-700 dark:text-purple-400 mt-1">
                        Kaynak: <?php echo escapeHtml($elevatedFromName); ?>
                    </p>
                    <form action="<?php echo APP_URL; ?>api/superadmin-elevate.php" method="POST" class="mt-2">
                        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                        <input type="hidden" name="action" value="stop">
                        <button type="submit" class="text-xs text-purple-700 dark:text-purple-400 hover:underline">← Kendi hesabıma dön</button>
                    </form>
                </div>
                <?php endif; ?>

                <?php if ($impersonated): ?>
                <div class="px-3 py-2 bg-amber-50 dark:bg-amber-900/20 border border-amber-200 dark:border-amber-800 rounded-lg">
                    <p class="text-xs text-amber-800 dark:text-amber-300 flex items-center gap-1">
                        <span>👤</span> <?php echo escapeHtml($user['name']); ?> olarak giriş yapıyorsunuz
                    </p>
                    <a href="<?php echo APP_URL; ?>api/impersonate.php?stop=1" class="block mt-2 text-xs text-amber-700 dark:text-amber-400 hover:underline">
                        ← Kendi hesabına dön
                    </a>
                </div>
                <?php endif; ?>

                <form action="<?php echo APP_URL; ?>api/logout.php" method="POST" class="w-full">
                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                    <button type="submit" class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20 transition-colors">
                        <span class="text-base">🚪</span> Çıkış Yap
                    </button>
                </form>
            </div>
        </aside>

        <!-- Main content -->
        <div class="flex-1 lg:ml-64 flex flex-col min-h-screen">
            <!-- Top header (mobile) -->
            <header class="lg:hidden h-14 border-b border-gray-200 dark:border-gray-700 flex items-center justify-between px-4 bg-white dark:bg-gray-800 z-20">
                <div class="flex items-center gap-3">
                    <button @click="sidebarOpen = !sidebarOpen" class="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-700">
                        <svg class="w-6 h-6" fill="none" stroke="currentColor" viewBox="0 0 24 24">
                            <path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M4 6h16M4 12h16M4 18h16"/>
                        </svg>
                    </button>
                    <span class="text-lg font-bold text-gray-900 dark:text-white">dailyTakip</span>
                </div>
                <div class="flex items-center gap-2">
                    <?php echo getUserAvatar($effectiveUser['name'], 'w-8 h-8'); ?>
                </div>
            </header>

            <!-- Mobile sidebar overlay -->
            <div x-show="sidebarOpen" x-transition:enter="transition-opacity ease-linear duration-150" x-transition:enter-start="opacity-0" x-transition:enter-end="opacity-100" x-transition:leave="transition-opacity ease-linear duration-150" x-transition:leave-start="opacity-100" x-transition:leave-end="opacity-0" class="lg:hidden fixed inset-0 bg-black bg-opacity-50 z-20" @click="sidebarOpen = false"></div>
            <aside x-show="sidebarOpen" x-transition:enter="transition ease-in-out duration-150" x-transition:enter-start="-translate-x-full" x-transition:enter-end="translate-x-0" x-transition:leave="transition ease-in-out duration-150" x-transition:leave-start="translate-x-0" x-transition:leave-end="-translate-x-full" class="lg:hidden fixed left-0 top-0 z-30 w-64 h-screen bg-white dark:bg-gray-800 border-r border-gray-200 dark:border-gray-700 print:hidden">
                <!-- Same sidebar content for mobile -->
                <div class="p-5 border-b border-gray-200 dark:border-gray-700">
                    <a href="<?php echo APP_URL; ?>index.php" class="text-xl font-bold text-gray-900 dark:text-white">dailyTakip</a>
                    <p class="text-xs text-gray-500 dark:text-gray-400 mt-0.5">Ekip Takip Sistemi</p>
                    <?php if ($showProjectSelector): ?>
                    <form method="POST" action="<?php echo APP_URL; ?>api/switch-project.php" class="mt-3">
                        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                        <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Proje</label>
                        <select name="project_id" onchange="this.form.submit()"
                                class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-2 py-1.5 focus:ring-2 focus:ring-blue-500">
                            <?php foreach ($accessibleProjects as $p): ?>
                            <option value="<?php echo (int)$p['id']; ?>" <?php echo ((int)$p['id'] === $activeProjectId) ? 'selected' : ''; ?>>
                                <?php echo escapeHtml($p['name']); ?>
                            </option>
                            <?php endforeach; ?>
                        </select>
                    </form>
                    <?php endif; ?>
                </div>
                <nav class="flex-1 p-3 space-y-1 overflow-y-auto" x-data="{ openMain: <?php echo $mainActiveNav ? 'true' : 'false'; ?>, openTeam: <?php echo $mgmtTeamActiveNav ? 'true' : 'false'; ?>, openOther: <?php echo $mgmtOtherActiveNav ? 'true' : 'false'; ?> }">
                    <?php
                        $pathOnly = parse_url($currentPath, PHP_URL_PATH);
                        $appBase = rtrim(parse_url(APP_URL, PHP_URL_PATH), '/');
                        $mainActive = (!$isSuperAdmin && (
                            $pathOnly === $appBase . '/' || $pathOnly === $appBase . '/index.php'
                            || basename($pathOnly) === 'daily.php'
                            || strpos($currentPath, 'todos.php') !== false
                            || basename($pathOnly) === 'status.php'
                            || strpos($currentPath, 'team-status.php') !== false
                            || strpos($currentPath, 'oncall.php') !== false
                            || strpos($currentPath, 'attendance.php') !== false
                            || strpos($currentPath, 'search.php') !== false
                        )) || (strpos($currentPath, 'support') !== false);
                    ?>
                    <div class="space-y-1">
                        <button type="button" @click="openMain = !openMain; if (openMain) { openTeam = false; openOther = false; }"
                                class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">
                            <span class="flex items-center gap-2"><span class="text-base">🧭</span> Ana Seçenekler</span>
                            <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openMain ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                        </button>
                        <div x-show="openMain" x-cloak class="pl-2 space-y-1">
                            <?php if (!$isSuperAdmin): ?>
                            <a href="<?php echo APP_URL; ?>index.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'index.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📊</span> Dashboard</a>
                            <a href="<?php echo APP_URL; ?>pages/daily.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo basename(parse_url($currentPath, PHP_URL_PATH)) === 'daily.php' ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📝</span> Daily Notlar</a>
                            <a href="<?php echo APP_URL; ?>pages/todos.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'todos.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>✅</span> Todo İşler</a>
                            <a href="<?php echo APP_URL; ?>pages/status.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo basename(parse_url($currentPath, PHP_URL_PATH)) === 'status.php' ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📍</span> Durum Takibi</a>
                            <a href="<?php echo APP_URL; ?>pages/team-status.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'team-status.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📅</span> Ekip Takvimi</a>
                            <a href="<?php echo APP_URL; ?>pages/oncall.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'oncall.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🔔</span> Nöbet Takvimi</a>
                            <a href="<?php echo APP_URL; ?>pages/attendance.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'attendance.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>✅</span> Katılım</a>
                            <a href="<?php echo APP_URL; ?>pages/search.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'search.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🔍</span> Arama</a>
                            <?php endif; // !isSuperAdmin ?>
                            <a href="<?php echo APP_URL; ?>pages/support.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'support') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🛟</span> Destek &amp; Talep</a>
                        </div>
                    </div>
                    <?php if ($isSuperAdmin || $canViewManagement): ?>
                    <?php
                        $mgmtTeamActive = (strpos($currentPath, 'admin/team.php') !== false)
                            || (strpos($currentPath, 'admin/login-logs.php') !== false)
                            || (strpos($currentPath, 'admin/activity-logs.php') !== false)
                            || (strpos($currentPath, 'admin/evaluations.php') !== false)
                            || (strpos($currentPath, 'admin/evaluation-criteria.php') !== false)
                            || (strpos($currentPath, 'admin/evaluation-detail.php') !== false)
                            || (strpos($currentPath, 'missing-daily-report.php') !== false)
                            || (strpos($currentPath, 'daily-summary.php') !== false)
                            || (strpos($currentPath, 'status-report.php') !== false);
                        $mgmtOtherActive = (strpos($currentPath, 'admin/projects.php') !== false)
                            || (strpos($currentPath, 'admin/users.php') !== false)
                            || (strpos($currentPath, 'admin/holidays.php') !== false)
                            || (strpos($currentPath, 'admin/jira-tasks.php') !== false)
                            || (strpos($currentPath, 'reports.php') !== false && strpos($currentPath, 'status-report.php') === false && strpos($currentPath, 'missing-daily-report.php') === false);
                    ?>
                    <div class="pt-3 pb-1"><p class="px-3 text-xs font-semibold uppercase text-gray-400">Yönetim</p></div>
                    <div class="space-y-1">
                        <button type="button" @click="openTeam = !openTeam; if (openTeam) { openMain = false; openOther = false; }"
                                class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">
                            <span class="flex items-center gap-2"><span class="text-base">👥</span> Ekip &amp; İzleme</span>
                            <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openTeam ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                        </button>
                        <div x-show="openTeam" x-cloak class="pl-2 space-y-1">
                            <?php if ($showTeamManagement): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/team.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/team.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>👥</span> Ekip Yönetimi</a>
                            <?php endif; ?>
                            <?php if ($isSuperAdmin || $showTeamManagement): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/login-logs.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/login-logs.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🕘</span> Giriş Kayıtları</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/activity-logs.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/activity-logs.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📜</span> İşlem Kayıtları</a>
                            <?php endif; ?>
                            <?php if ($canViewManagement && !$isSuperAdmin): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/evaluations.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/evaluations.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📝</span> Personel Değerlendirme</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/evaluation-criteria.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/evaluation-criteria.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📋</span> Kriter Yönetimi</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/evaluation-detail.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/evaluation-detail.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📈</span> Personel Değerlendirme Raporu</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/missing-daily-report.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'missing-daily-report.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>⚠️</span> Eksik Daily Raporu</a>
                            <a href="<?php echo APP_URL; ?>pages/daily-summary.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'daily-summary.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📚</span> Günlük Özet</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/status-report.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'status-report.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📌</span> Durum Raporu</a>
                            <?php endif; ?>
                        </div>

                        <button type="button" @click="openOther = !openOther; if (openOther) { openMain = false; openTeam = false; }"
                                class="w-full flex items-center justify-between gap-2 px-3 py-2 rounded-lg text-sm font-medium text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">
                            <span class="flex items-center gap-2"><span class="text-base">⚙️</span> Diğer Yönetim</span>
                            <svg class="w-4 h-4 text-gray-400 transition-transform" :class="openOther ? 'rotate-180' : ''" fill="none" stroke="currentColor" viewBox="0 0 24 24"><path stroke-linecap="round" stroke-linejoin="round" stroke-width="2" d="M19 9l-7 7-7-7"/></svg>
                        </button>
                        <div x-show="openOther" x-cloak class="pl-2 space-y-1">
                            <?php if ($isSuperAdmin && function_exists('db_pdo_get_all_projects')): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/projects.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/projects.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📁</span> Proje Yönetimi</a>
                            <?php endif; ?>
                            <?php if ($isSuperAdmin): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/users.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/users.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>👤</span> Kullanıcılar</a>
                            <?php endif; ?>
                            <?php if ($canViewManagement && !$isSuperAdmin): ?>
                            <a href="<?php echo APP_URL; ?>pages/admin/holidays.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/holidays.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🎉</span> Tatiller</a>
                            <a href="<?php echo APP_URL; ?>pages/admin/jira-tasks.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'admin/jira-tasks.php') !== false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>🔗</span> Jira İşleri</a>
                            <a href="<?php echo APP_URL; ?>pages/reports.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm <?php echo strpos($currentPath, 'reports.php') !== false && strpos($currentPath, 'status-report.php') === false && strpos($currentPath, 'missing-daily-report.php') === false ? 'bg-blue-600 text-white' : 'text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700'; ?>"><span>📊</span> Raporlar</a>
                            <?php endif; ?>
                        </div>
                    </div>
                    <?php endif; ?>
                </nav>
                <div class="p-3 border-t border-gray-200 dark:border-gray-700 space-y-1">
                    <button onclick="toggleDarkMode()" class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-gray-500 dark:text-gray-400 hover:bg-gray-100 dark:hover:bg-gray-700 transition-colors">
                        <span id="mobileDarkModeIcon" class="text-base">🌙</span>
                        <span id="mobileDarkModeLabel">Karanlık Mod</span>
                    </button>
                    <a href="<?php echo APP_URL; ?>pages/profile.php" class="flex items-center gap-3 px-3 py-2 rounded-lg text-sm text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700">
                        <?php echo getUserAvatar($effectiveUser['name'], 'w-7 h-7'); ?>
                        <div class="flex-1 min-w-0"><p class="text-sm font-medium truncate"><?php echo escapeHtml($effectiveUser['name']); ?></p><p class="text-xs text-gray-500 dark:text-gray-400 truncate"><?php echo escapeHtml(getRoleLabel($effectiveUser['role'])); ?></p></div>
                    </a>
                    <?php if ($canElevateSuperAdmin): ?>
                    <button type="button" onclick="openSuperAdminModal()" class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-purple-700 dark:text-purple-300 hover:bg-purple-50 dark:hover:bg-purple-900/20">
                        <span>🔐</span> Super Admin Girişi
                    </button>
                    <?php endif; ?>
                    <?php if ($isElevatedSuperAdmin): ?>
                    <div class="px-3 py-2 bg-purple-50 dark:bg-purple-900/20 border border-purple-200 dark:border-purple-800 rounded-lg">
                        <p class="text-xs text-purple-800 dark:text-purple-300">🔐 Super Admin modundasınız</p>
                        <p class="text-xs text-purple-700 dark:text-purple-400 mt-1">Kaynak: <?php echo escapeHtml($elevatedFromName); ?></p>
                        <form action="<?php echo APP_URL; ?>api/superadmin-elevate.php" method="POST" class="mt-2">
                            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                            <input type="hidden" name="action" value="stop">
                            <button type="submit" class="text-xs text-purple-700 dark:text-purple-400 hover:underline">← Kendi hesabıma dön</button>
                        </form>
                    </div>
                    <?php endif; ?>
                    <?php if ($impersonated): ?>
                    <div class="px-3 py-2 bg-amber-50 dark:bg-amber-900/20 border border-amber-200 dark:border-amber-800 rounded-lg">
                        <p class="text-xs text-amber-800 dark:text-amber-300">👤 <?php echo escapeHtml($user['name']); ?> olarak giriş yapıyorsunuz</p>
                        <a href="<?php echo APP_URL; ?>api/impersonate.php?stop=1" class="block mt-2 text-xs text-amber-700 dark:text-amber-400 hover:underline">← Kendi hesabına dön</a>
                    </div>
                    <?php endif; ?>
                    <form action="<?php echo APP_URL; ?>api/logout.php" method="POST"><input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>"><button type="submit" class="flex items-center gap-3 w-full px-3 py-2 rounded-lg text-sm text-red-500 hover:bg-red-50 dark:hover:bg-red-900/20"><span>🚪</span> Çıkış Yap</button></form>
                </div>
            </aside>

            <!-- Super Admin elevation banner -->
            <?php if ($isElevatedSuperAdmin): ?>
            <div class="bg-purple-50 dark:bg-purple-900/20 border-b border-purple-200 dark:border-purple-800 px-6 py-2 flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span class="text-purple-800 dark:text-purple-300">🔐</span>
                    <span class="text-sm font-medium text-purple-800 dark:text-purple-300">
                        Super Admin modundasınız (Kaynak: <?php echo escapeHtml($elevatedFromName); ?>)
                    </span>
                </div>
                <form action="<?php echo APP_URL; ?>api/superadmin-elevate.php" method="POST">
                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                    <input type="hidden" name="action" value="stop">
                    <button type="submit" class="text-sm text-purple-700 dark:text-purple-400 hover:underline">Kendi hesabıma dön</button>
                </form>
            </div>
            <?php endif; ?>

            <!-- Impersonation banner -->
            <?php if ($impersonated): ?>
            <div class="bg-amber-50 dark:bg-amber-900/20 border-b border-amber-200 dark:border-amber-800 px-6 py-2 flex items-center justify-between">
                <div class="flex items-center gap-2">
                    <span class="text-amber-800 dark:text-amber-300">👤</span>
                    <span class="text-sm font-medium text-amber-800 dark:text-amber-300">
                        <?php echo escapeHtml($user['name']); ?> olarak oturum açtınız (<?php echo escapeHtml($impersonatedUser['name']); ?>)
                    </span>
                </div>
                <a href="<?php echo APP_URL; ?>api/impersonate.php?stop=1" class="text-sm text-amber-700 dark:text-amber-400 hover:underline">Kendi hesabına dön</a>
            </div>
            <?php endif; ?>

            <!-- Eksik daily uyarısı (son 7 gün) -->
            <?php if (!empty($missingDailyDates)): ?>
            <div class="bg-red-50 dark:bg-red-950/40 border-b border-red-300 dark:border-red-800 px-6 py-3 print:hidden" role="alert">
                <div class="flex flex-wrap items-center justify-between gap-3">
                    <div class="flex items-start gap-3">
                        <span class="text-xl leading-none">⚠️</span>
                        <div>
                            <p class="text-sm font-semibold text-red-800 dark:text-red-200">
                                Son 7 günde <?php echo count($missingDailyDates); ?> gün için daily notu eksik
                            </p>
                            <div class="flex flex-wrap items-center gap-1.5 mt-1.5">
                                <span class="text-xs text-red-700 dark:text-red-300 mr-1">Eksik günler (tıklayıp o güne not ekleyin):</span>
                                <?php foreach ($missingDailyDates as $missingDate): ?>
                                <a href="<?php echo APP_URL; ?>pages/daily.php?addDate=<?php echo escapeHtml($missingDate); ?>"
                                   title="<?php echo escapeHtml(formatDateShort($missingDate)); ?> gününe not ekle"
                                   class="inline-flex items-center gap-1 px-2 py-0.5 rounded-md bg-red-100 dark:bg-red-900/40 border border-red-300 dark:border-red-700 text-xs font-medium text-red-800 dark:text-red-200 hover:bg-red-200 dark:hover:bg-red-800/60">
                                    + <?php echo escapeHtml(formatDateShort($missingDate)); ?>
                                </a>
                                <?php endforeach; ?>
                            </div>
                        </div>
                    </div>
                    <a href="<?php echo APP_URL; ?>pages/daily.php?addDate=<?php echo escapeHtml($missingDailyDates[0]); ?>"
                       class="shrink-0 px-3 py-1.5 rounded-lg bg-red-600 text-white text-sm font-medium hover:bg-red-700">
                        Not ekle →
                    </a>
                </div>
            </div>
            <?php endif; ?>

            <?php if ($canElevateSuperAdmin): ?>
            <!-- Super Admin giris modali -->
            <div id="superAdminModal" class="hidden fixed inset-0 z-50 flex items-center justify-center bg-black/50 p-4">
                <div class="w-full max-w-md bg-white dark:bg-gray-800 rounded-2xl shadow-xl border border-gray-200 dark:border-gray-700 p-6">
                    <div class="flex items-start justify-between mb-4">
                        <div>
                            <h2 class="text-lg font-bold text-gray-900 dark:text-white">Super Admin Girişi</h2>
                            <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">Super admin e-posta ve şifresi ile oturumunuzu yükseltin.</p>
                        </div>
                        <button type="button" onclick="closeSuperAdminModal()" class="text-gray-400 hover:text-gray-600 dark:hover:text-gray-200 text-xl leading-none" aria-label="Kapat">&times;</button>
                    </div>
                    <form action="<?php echo APP_URL; ?>api/superadmin-elevate.php" method="POST" class="space-y-4">
                        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                        <input type="hidden" name="action" value="elevate">
                        <div>
                            <label for="superadmin_email" class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Super Admin E-posta</label>
                            <input type="email" id="superadmin_email" name="superadmin_email" required autocomplete="off"
                                   class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-purple-500"
                                   placeholder="superadmin@ornek.com">
                        </div>
                        <div>
                            <label for="superadmin_password" class="block text-sm font-medium text-gray-700 dark:text-gray-300 mb-1">Super Admin Şifre</label>
                            <input type="password" id="superadmin_password" name="superadmin_password" required autocomplete="off"
                                   class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-gray-900 dark:text-white focus:outline-none focus:ring-2 focus:ring-purple-500"
                                   placeholder="••••••••">
                        </div>
                        <div class="flex items-center justify-end gap-2 pt-2">
                            <button type="button" onclick="closeSuperAdminModal()" class="px-4 py-2 text-sm rounded-lg border border-gray-300 dark:border-gray-600 text-gray-700 dark:text-gray-300 hover:bg-gray-100 dark:hover:bg-gray-700">Vazgeç</button>
                            <button type="submit" class="px-4 py-2 text-sm rounded-lg bg-purple-600 text-white hover:bg-purple-700">Giriş Yap</button>
                        </div>
                    </form>
                </div>
            </div>
            <script>
                function openSuperAdminModal() {
                    var m = document.getElementById('superAdminModal');
                    if (m) m.classList.remove('hidden');
                }
                function closeSuperAdminModal() {
                    var m = document.getElementById('superAdminModal');
                    if (m) m.classList.add('hidden');
                }
                document.addEventListener('keydown', function (e) {
                    if (e.key === 'Escape') closeSuperAdminModal();
                });
            </script>
            <?php endif; ?>

            <!-- Main content area -->
            <main class="flex-1 p-6" x-data="{ sidebarOpen: false }">
    <?php else: ?>
    <!-- Not logged in - just main content -->
    <main class="flex-1 min-h-screen">
    <?php endif; ?>
