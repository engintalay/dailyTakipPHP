<?php
/**
 * Destek & Talep - talep listesi
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();

$pageTitle = 'Destek & Talep';
$currentPath = 'pages/support.php';

// Filters
$filterSearch = isset($_GET['q']) ? trim($_GET['q']) : '';
$filterType = isset($_GET['type']) ? $_GET['type'] : '';
$filterStatus = isset($_GET['status']) ? $_GET['status'] : '';
$filterPriority = isset($_GET['priority']) ? $_GET['priority'] : '';
$filterModule = isset($_GET['module']) ? trim($_GET['module']) : '';
$filterAssignee = isset($_GET['assignee']) ? $_GET['assignee'] : '';
$filterOpen = !empty($_GET['open']);

if (!array_key_exists($filterType, getSupportTypeLabels())) $filterType = '';
if (!array_key_exists($filterStatus, getSupportStatusLabels())) $filterStatus = '';
if (!array_key_exists($filterPriority, getSupportPriorityLabels())) $filterPriority = '';

$filters = array();
if ($filterSearch !== '') $filters['search'] = $filterSearch;
if ($filterType !== '') $filters['type'] = $filterType;
if ($filterStatus !== '') $filters['status'] = $filterStatus;
if ($filterPriority !== '') $filters['priority'] = $filterPriority;
if ($filterModule !== '') $filters['module'] = $filterModule;
if ($filterAssignee !== '') $filters['assignee_id'] = $filterAssignee;
if ($filterOpen) $filters['open_only'] = true;

$requests = getSupportRequests($filters);
$counts = getSupportRequestCounts();
$users = function_exists('getAllUsersGlobal') ? getAllUsersGlobal(true) : getAllUsers(true);

$modules = getSupportRequestModules();
$commonModules = array('Daily Notlar', 'Durum Takibi', 'Tatiller', 'Raporlar', 'Jira İşleri', 'Yetkilendirme', 'Katılım', 'Nöbet Takvimi', 'Ekip Takvimi');
$modules = array_values(array_unique(array_merge($commonModules, $modules)));
sort($modules);

$hasAnyFilter = $filterSearch !== '' || $filterType !== '' || $filterStatus !== '' || $filterPriority !== ''
    || $filterModule !== '' || $filterAssignee !== '' || $filterOpen;

include __DIR__ . '/../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex flex-wrap items-start justify-between gap-4">
        <div>
            <h1 class="text-2xl font-bold">Destek &amp; Talep</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                dailyTakip için hata, geliştirme, iyileştirme ve destek taleplerini toplayın ve takip edin.
            </p>
        </div>
        <a href="<?php echo APP_URL; ?>pages/support-form.php"
           class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">
            + Yeni Talep
        </a>
    </div>

    <!-- Özet kartları -->
    <div class="grid grid-cols-2 md:grid-cols-3 xl:grid-cols-6 gap-3">
        <a href="<?php echo APP_URL; ?>pages/support.php?open=1"
           class="rounded-xl border border-blue-200 dark:border-blue-800 bg-blue-50 dark:bg-blue-950/40 p-3 hover:border-blue-400 transition-colors">
            <div class="text-xs font-medium text-blue-800 dark:text-blue-200">Açık</div>
            <div class="text-2xl font-bold text-blue-950 dark:text-blue-100 mt-1"><?php echo (int)$counts['open_count']; ?></div>
        </a>
        <a href="<?php echo APP_URL; ?>pages/support.php?status=NEW"
           class="rounded-xl border border-slate-200 dark:border-slate-700 bg-slate-50 dark:bg-slate-800/40 p-3 hover:border-slate-400 transition-colors">
            <div class="text-xs font-medium text-slate-700 dark:text-slate-300">Yeni</div>
            <div class="text-2xl font-bold text-slate-900 dark:text-slate-100 mt-1"><?php echo (int)$counts['new_count']; ?></div>
        </a>
        <a href="<?php echo APP_URL; ?>pages/support.php?status=IN_PROGRESS"
           class="rounded-xl border border-sky-200 dark:border-sky-800 bg-sky-50 dark:bg-sky-950/40 p-3 hover:border-sky-400 transition-colors">
            <div class="text-xs font-medium text-sky-800 dark:text-sky-200">Geliştiriliyor</div>
            <div class="text-2xl font-bold text-sky-950 dark:text-sky-100 mt-1"><?php echo (int)$counts['in_progress_count']; ?></div>
        </a>
        <a href="<?php echo APP_URL; ?>pages/support.php?status=IN_TEST"
           class="rounded-xl border border-cyan-200 dark:border-cyan-800 bg-cyan-50 dark:bg-cyan-950/40 p-3 hover:border-cyan-400 transition-colors">
            <div class="text-xs font-medium text-cyan-800 dark:text-cyan-200">Testte</div>
            <div class="text-2xl font-bold text-cyan-950 dark:text-cyan-100 mt-1"><?php echo (int)$counts['in_test_count']; ?></div>
        </a>
        <a href="<?php echo APP_URL; ?>pages/support.php?status=DONE"
           class="rounded-xl border border-emerald-200 dark:border-emerald-800 bg-emerald-50 dark:bg-emerald-950/40 p-3 hover:border-emerald-400 transition-colors">
            <div class="text-xs font-medium text-emerald-800 dark:text-emerald-200">Tamamlanan</div>
            <div class="text-2xl font-bold text-emerald-950 dark:text-emerald-100 mt-1"><?php echo (int)$counts['done_count']; ?></div>
        </a>
        <a href="<?php echo APP_URL; ?>pages/support.php?priority=CRITICAL"
           class="rounded-xl border border-red-200 dark:border-red-800 bg-red-50 dark:bg-red-950/40 p-3 hover:border-red-400 transition-colors">
            <div class="text-xs font-medium text-red-800 dark:text-red-200">Kritik (açık)</div>
            <div class="text-2xl font-bold text-red-950 dark:text-red-100 mt-1"><?php echo (int)$counts['critical_count']; ?></div>
        </a>
    </div>

    <!-- Filtreler -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4">
        <form method="GET" action="<?php echo APP_URL; ?>pages/support.php" class="flex flex-wrap items-end gap-3">
            <div class="min-w-[200px] flex-1">
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Arama</label>
                <input type="text" name="q" value="<?php echo escapeHtml($filterSearch); ?>" placeholder="Başlık, açıklama, adım..."
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Tür</label>
                <select name="type" class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Tümü</option>
                    <?php foreach (getSupportTypeLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $filterType === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Durum</label>
                <select name="status" class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Tümü</option>
                    <?php foreach (getSupportStatusLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $filterStatus === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Öncelik</label>
                <select name="priority" class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Tümü</option>
                    <?php foreach (getSupportPriorityLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $filterPriority === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Modül</label>
                <select name="module" class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Tümü</option>
                    <?php foreach ($modules as $module): ?>
                    <option value="<?php echo escapeHtml($module); ?>" <?php echo $filterModule === $module ? 'selected' : ''; ?>><?php echo escapeHtml($module); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-xs font-medium text-gray-700 dark:text-gray-300 mb-1">Atanan</label>
                <select name="assignee" class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Tümü</option>
                    <option value="__none__" <?php echo $filterAssignee === '__none__' ? 'selected' : ''; ?>>Atanmamış</option>
                    <?php foreach ($users as $u): ?>
                    <option value="<?php echo escapeHtml($u['id']); ?>" <?php echo $filterAssignee === $u['id'] ? 'selected' : ''; ?>><?php echo escapeHtml($u['name']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <label class="inline-flex items-center gap-2 px-2 py-2 text-sm text-gray-700 dark:text-gray-300 cursor-pointer">
                <input type="checkbox" name="open" value="1" <?php echo $filterOpen ? 'checked' : ''; ?> class="rounded">
                Sadece açık
            </label>
            <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">Filtrele</button>
            <?php if ($hasAnyFilter): ?>
            <a href="<?php echo APP_URL; ?>pages/support.php" class="px-3 py-2 text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200">Temizle</a>
            <?php endif; ?>
        </form>
    </div>

    <!-- Talep listesi -->
    <?php if (empty($requests)): ?>
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-8 text-center">
        <p class="text-sm text-gray-500 dark:text-gray-400">
            <?php echo $hasAnyFilter ? 'Filtrelere uygun talep bulunamadı.' : 'Henüz talep bulunmuyor. İlk talebi oluşturarak başlayın.'; ?>
        </p>
    </div>
    <?php else: ?>
    <div class="space-y-3">
        <?php foreach ($requests as $r):
            $desc = isset($r['description']) ? trim($r['description']) : '';
            if ($desc !== '') {
                $descShort = function_exists('mb_substr') ? mb_substr($desc, 0, 180, 'UTF-8') : substr($desc, 0, 180);
                if ((function_exists('mb_strlen') ? mb_strlen($desc, 'UTF-8') : strlen($desc)) > 180) $descShort .= '…';
            } else {
                $descShort = '';
            }
        ?>
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-4 hover:border-blue-300 dark:hover:border-blue-700 transition-colors">
            <div class="flex flex-wrap items-start justify-between gap-3">
                <div class="min-w-0 flex-1">
                    <div class="flex flex-wrap items-center gap-2">
                        <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportTypeBadgeClass($r['type']); ?>">
                            <?php echo escapeHtml(getSupportTypeLabel($r['type'])); ?>
                        </span>
                        <a href="<?php echo APP_URL; ?>pages/support-detail.php?id=<?php echo urlencode($r['id']); ?>"
                           class="font-semibold text-gray-900 dark:text-white hover:text-blue-600 dark:hover:text-blue-400">
                            <?php echo escapeHtml($r['title']); ?>
                        </a>
                    </div>
                    <?php if ($descShort !== ''): ?>
                    <p class="text-sm text-gray-600 dark:text-gray-300 mt-2 whitespace-pre-wrap"><?php echo escapeHtml($descShort); ?></p>
                    <?php endif; ?>
                    <div class="flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-gray-500 dark:text-gray-400 mt-2">
                        <?php if (!empty($r['module'])): ?>
                        <span>Modül: <span class="font-medium text-gray-700 dark:text-gray-300"><?php echo escapeHtml($r['module']); ?></span></span>
                        <?php endif; ?>
                        <span>Ortam: <?php echo escapeHtml(getSupportEnvironmentLabel($r['environment'])); ?></span>
                        <span>Bildiren: <?php echo escapeHtml($r['reporter_name']); ?></span>
                        <span>Atanan: <?php echo !empty($r['assignee_name']) ? escapeHtml($r['assignee_name']) : 'Atanmadı'; ?></span>
                        <span>Güncelleme: <?php echo escapeHtml(formatDateTime($r['updated_at'])); ?></span>
                    </div>
                </div>
                <div class="flex flex-col items-end gap-2 shrink-0">
                    <div class="flex flex-wrap items-center justify-end gap-1.5">
                        <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportStatusBadgeClass($r['status']); ?>">
                            <?php echo escapeHtml(getSupportStatusLabel($r['status'])); ?>
                        </span>
                        <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportPriorityBadgeClass($r['priority']); ?>">
                            <?php echo escapeHtml(getSupportPriorityLabel($r['priority'])); ?>
                        </span>
                    </div>
                    <div class="flex items-center gap-3 text-xs text-gray-500 dark:text-gray-400">
                        <span title="Yorumlar">💬 <?php echo (int)$r['comment_count']; ?></span>
                        <span title="Ekler">📎 <?php echo (int)$r['attachment_count']; ?></span>
                    </div>
                    <a href="<?php echo APP_URL; ?>pages/support-detail.php?id=<?php echo urlencode($r['id']); ?>"
                       class="text-xs font-medium text-blue-600 dark:text-blue-400 hover:underline">Detay →</a>
                </div>
            </div>
        </div>
        <?php endforeach; ?>
    </div>
    <?php endif; ?>
</div>

<?php include __DIR__ . '/../includes/footer.php'; ?>
