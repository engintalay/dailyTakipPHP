<?php
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireManagementAccess();
$isAdmin = isAdmin($currentUser);

$pageTitle = 'Tatil Yönetimi';
$currentPath = 'pages/admin/holidays.php';

// Eksik DB kolonu (migration) icin dost hata mesaji
function _holiday_db_hint($e) {
    $msg = $e->getMessage();
    if (strpos($msg, 'is_half_day') !== false) {
        return 'Veritabanı güncellenmemiş: lütfen sunucuda çalıştırın — sudo -u postgres psql -d dailytakip -f /var/www/html/dailyTakip/upgrade_holidays_half_day.sql';
    }
    return 'Veritabanı hatası: ' . $msg;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    if (!$isAdmin) {
        http_response_code(403);
        exit('Salt okunur kullanıcılar değişiklik yapamaz.');
    }
    $csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
    if (verifyCsrfToken($csrf)) {
        $action = isset($_POST['action']) ? $_POST['action'] : '';
        if ($action === 'save') {
            $date = isset($_POST['date']) ? trim($_POST['date']) : '';
            $name = trim(isset($_POST['name']) ? $_POST['name'] : '');
            $isHalfDay = !empty($_POST['is_half_day']);
            $originalDate = isset($_POST['original_date']) ? trim($_POST['original_date']) : '';

            if ($date && $name) {
                try {
                    if ($originalDate !== '') {
                        $updated = updateHoliday($originalDate, $date, $name, $isHalfDay);
                        if ($updated) {
                            flash('success', 'Tatil güncellendi');
                        } else {
                            flash('error', 'Güncelleme başarısız: kayıt bulunamadı veya hedef tarihte zaten bir tatil var');
                        }
                    } else {
                        saveHoliday($date, $name, $isHalfDay);
                        flash('success', $isHalfDay ? 'Yarım gün tatili kaydedildi' : 'Tatil kaydedildi');
                    }
                } catch (PDOException $e) {
                    flash('error', _holiday_db_hint($e));
                }
            } else {
                flash('error', 'Tarih ve açıklama gerekli');
            }
        } elseif ($action === 'delete') {
            $date = isset($_POST['date']) ? $_POST['date'] : '';
            if ($date) {
                deleteHoliday($date);
                flash('success', 'Tatil silindi');
            }
        }
    }
    header('Location: ' . APP_URL . 'pages/admin/holidays.php');
    exit;
}

$holidays = getHolidays();
usort($holidays, function($a, $b) { return strcmp($a['date'], $b['date']); });

$holidaysByYear = array();
foreach ($holidays as $h) {
    $y = substr(isset($h['date']) ? $h['date'] : '', 0, 4);
    if ($y === '' || !ctype_digit($y)) { $y = 'Diger'; }
    if (!isset($holidaysByYear[$y])) $holidaysByYear[$y] = array();
    $holidaysByYear[$y][] = $h;
}
$years = array_keys($holidaysByYear);
rsort($years, SORT_STRING);
$selectedYear = isset($_GET['year']) ? trim($_GET['year']) : '';
if ($selectedYear === '' || !isset($holidaysByYear[$selectedYear])) {
    $currentYear = date('Y');
    if (isset($holidaysByYear[$currentYear])) {
        $selectedYear = $currentYear;
    } elseif (!empty($years)) {
        $selectedYear = $years[0];
    } else {
        $selectedYear = $currentYear;
    }
}
$visibleHolidays = isset($holidaysByYear[$selectedYear]) ? $holidaysByYear[$selectedYear] : array();

$syncResult = null;
if (isset($_SESSION['holiday_sync_result'])) {
    $syncResult = $_SESSION['holiday_sync_result'];
    unset($_SESSION['holiday_sync_result']);
}

include __DIR__ . '/../../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-center justify-between">
        <div class="flex items-center gap-3">
            <a href="<?php echo APP_URL; ?>index.php" class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200">← Geri</a>
            <h1 class="text-2xl font-bold">Tatil Yönetimi</h1>
        </div>
        <?php if ($isAdmin): ?>
        <button type="button" onclick="toggleHolidayForm()"
                id="holidayFormToggle"
                class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">+ Yeni Tatil</button>
        <?php endif; ?>
    </div>

    <?php if ($isAdmin): ?>
    <form id="addForm" method="POST" class="hidden bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <input type="hidden" name="action" value="save">
        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
        <input type="hidden" name="original_date" id="holidayOriginalDate" value="">
        <h2 id="holidayFormTitle" class="text-lg font-semibold">Yeni Tatil</h2>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Tarih</label>
                <input type="date" name="date" id="holidayDate" required
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Tatil Adı</label>
                <input type="text" name="name" id="holidayName" required placeholder="Örn: Ramazan Bayramı"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700">
            </div>
        </div>
        <label class="flex items-center gap-2 text-sm cursor-pointer">
            <input type="checkbox" name="is_half_day" id="holidayHalfDay" value="1" class="rounded">
            <span>Yarım gün <span class="text-xs text-gray-500 dark:text-gray-400">(takvimde turuncu gösterilir)</span></span>
        </label>
        <div class="flex items-center gap-2">
            <button type="submit" id="holidaySubmitBtn" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">Kaydet</button>
            <button type="button" onclick="resetHolidayForm()" class="px-4 py-2 border border-gray-300 dark:border-gray-600 rounded-lg text-sm hover:bg-gray-100 dark:hover:bg-gray-700">Vazgeç</button>
        </div>
    </form>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <div>
            <h2 class="text-lg font-semibold">Sybase'den Tatil Senkronizasyonu</h2>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                EVDO (<?php echo escapeHtml(defined('SYBASE_HOST') ? SYBASE_HOST : ''); ?>:<?php echo escapeHtml(defined('SYBASE_PORT') ? SYBASE_PORT : ''); ?>)
                üzerindeki <code>PTATILGUNLERI</code> ve <code>PYARIM_CALISMA_GUNLERI</code> tablolarından çeker.
            </p>
        </div>
        <form method="POST" action="<?php echo APP_URL; ?>api/holidays-sync.php" class="flex flex-wrap items-end gap-3">
            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
            <div>
                <label class="block text-sm font-medium mb-1">Başlangıç Tarihi</label>
                <input type="date" name="from" value="<?php echo escapeHtml(date('Y-01-01')); ?>"
                       class="px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
            <button type="submit" name="dry_run" value="1"
                    class="px-4 py-2 border border-gray-300 dark:border-gray-600 rounded-lg text-sm hover:bg-gray-100 dark:hover:bg-gray-700">
                Önizle (Dry-run)
            </button>
            <button type="submit"
                    onclick="return confirm('Sybase\\'den tatiller senkronize edilecek. Devam edilsin mi?');"
                    class="px-4 py-2 bg-emerald-600 text-white rounded-lg text-sm hover:bg-emerald-700">
                Senkronize Et
            </button>
        </form>

        <?php if ($syncResult): ?>
        <div class="border border-gray-200 dark:border-gray-700 rounded-lg p-3 bg-gray-50 dark:bg-gray-900/40">
            <div class="flex items-center justify-between mb-2">
                <span class="text-sm font-medium">
                    <?php echo !empty($syncResult['dry_run']) ? 'Önizleme Sonucu' : 'Senkronizasyon Sonucu'; ?>
                    <?php if (!empty($syncResult['ok'])): ?>
                        <span class="text-emerald-600 dark:text-emerald-400">(başarılı)</span>
                    <?php else: ?>
                        <span class="text-red-600 dark:text-red-400">(hata)</span>
                    <?php endif; ?>
                </span>
                <?php if (!empty($syncResult['stats'])): ?>
                <span class="text-xs text-gray-500 dark:text-gray-400">
                    eklenen=<?php echo (int)$syncResult['stats']['insert']; ?>,
                    güncellenen=<?php echo (int)$syncResult['stats']['update']; ?>,
                    atlanan=<?php echo (int)$syncResult['stats']['skip']; ?>,
                    hata=<?php echo (int)$syncResult['stats']['error']; ?>
                </span>
                <?php endif; ?>
            </div>
            <?php if (!empty($syncResult['error'])): ?>
            <div class="text-sm text-red-600 dark:text-red-400 mb-2"><?php echo escapeHtml($syncResult['error']); ?></div>
            <?php endif; ?>
            <?php if (!empty($syncResult['lines']) && is_array($syncResult['lines'])): ?>
            <pre class="text-xs whitespace-pre-wrap text-gray-700 dark:text-gray-300 max-h-64 overflow-auto"><?php echo escapeHtml(implode("\n", $syncResult['lines'])); ?></pre>
            <?php endif; ?>
        </div>
        <?php endif; ?>
    </div>
    <?php endif; ?>

    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl overflow-hidden">
        <div class="p-4 border-b border-gray-200 dark:border-gray-700 flex flex-wrap items-center justify-between gap-3">
            <div>
                <h2 class="font-semibold">Tatiller (Yıl: <?php echo escapeHtml($selectedYear); ?>)</h2>
                <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">Toplam <?php echo count($holidays); ?> kayıt, bu yıl <?php echo count($visibleHolidays); ?> kayıt.</p>
            </div>
            <?php if (!empty($years)): ?>
            <div class="flex flex-wrap gap-2">
                <?php foreach ($years as $y): $isActive = ($y === $selectedYear); ?>
                <a href="<?php echo APP_URL; ?>pages/admin/holidays.php?year=<?php echo urlencode($y); ?>"
                   class="px-3 py-1.5 text-xs rounded-lg border <?php echo $isActive ? 'bg-blue-600 text-white border-blue-600' : 'bg-white dark:bg-gray-700 text-gray-700 dark:text-gray-200 border-gray-300 dark:border-gray-600 hover:bg-gray-100 dark:hover:bg-gray-600'; ?>">
                    <?php echo escapeHtml($y); ?>
                    <span class="opacity-75">(<?php echo count($holidaysByYear[$y]); ?>)</span>
                </a>
                <?php endforeach; ?>
            </div>
            <?php endif; ?>
        </div>
        <table class="w-full text-sm">
            <thead class="bg-gray-50 dark:bg-gray-700/50">
                <tr>
                    <th class="text-left p-3 font-medium">Tarih</th>
                    <th class="text-left p-3 font-medium">Tatil Adı</th>
                    <th class="text-left p-3 font-medium">Tür</th>
                    <th class="text-right p-3 font-medium"><?php echo $isAdmin ? 'İşlem' : ''; ?></th>
                </tr>
            </thead>
            <tbody>
                <?php if (empty($visibleHolidays)): ?>
                <tr class="border-t border-gray-200 dark:border-gray-700">
                    <td colspan="4" class="p-6 text-center text-sm text-gray-500 dark:text-gray-400">Bu yıl için tatil kaydı yok.</td>
                </tr>
                <?php else: ?>
                <?php foreach ($visibleHolidays as $h): ?>
                <tr class="border-t border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50">
                    <td class="p-3"><?php echo escapeHtml(formatDateShort($h['date'])); ?></td>
                    <td class="p-3 font-medium"><?php echo escapeHtml($h['name']); ?></td>
                    <td class="p-3">
                        <?php if (!empty($h['is_half_day'])): ?>
                        <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-orange-100 text-orange-700 dark:bg-orange-900/30 dark:text-orange-400">🕐 Yarım gün</span>
                        <?php else: ?>
                        <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400">Tam gün</span>
                        <?php endif; ?>
                    </td>
                    <td class="p-3 text-right space-x-2">
                        <?php if ($isAdmin): ?>
                        <button type="button"
                                onclick='editHoliday(<?php echo escapeHtml(json_encode($h['date'])); ?>, <?php echo escapeHtml(json_encode($h['name'])); ?>, <?php echo !empty($h['is_half_day']) ? 'true' : 'false'; ?>)'
                                class="px-2 py-1 text-xs bg-blue-100 text-blue-700 rounded hover:bg-blue-200 dark:bg-blue-900/30 dark:text-blue-400">Düzenle</button>
                        <form method="POST" style="display:inline" onsubmit="return confirm('Bu tatili silmek istediğinize emin misiniz?');">
                            <input type="hidden" name="action" value="delete">
                            <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                            <input type="hidden" name="date" value="<?php echo $h['date']; ?>">
                            <button type="submit" class="px-2 py-1 text-xs bg-red-100 text-red-700 rounded hover:bg-red-200 dark:bg-red-900/30 dark:text-red-400">Sil</button>
                        </form>
                        <?php endif; ?>
                    </td>
                </tr>
                <?php endforeach; ?>
                <?php endif; ?>
            </tbody>
        </table>
    </div>

    <p class="text-xs text-gray-500 dark:text-gray-400">
        Tatiller nöbet takviminde otomatik olarak hariç tutulur. Her yıl güncellenmesi gerekebilir.
    </p>
</div>

<?php if ($isAdmin): ?>
<script>
    function toggleHolidayForm() {
        var form = document.getElementById('addForm');
        if (!form) return;
        if (form.classList.contains('hidden')) {
            resetHolidayForm();
            form.classList.remove('hidden');
        } else {
            form.classList.add('hidden');
        }
        updateHolidayToggle();
    }

    function updateHolidayToggle() {
        var form = document.getElementById('addForm');
        var btn = document.getElementById('holidayFormToggle');
        if (!form || !btn) return;
        btn.textContent = form.classList.contains('hidden') ? '+ Yeni Tatil' : 'İptal';
    }

    function editHoliday(date, name, isHalfDay) {
        var form = document.getElementById('addForm');
        if (!form) return;
        document.getElementById('holidayOriginalDate').value = date;
        document.getElementById('holidayDate').value = date;
        document.getElementById('holidayName').value = name;
        document.getElementById('holidayHalfDay').checked = !!isHalfDay;
        document.getElementById('holidayFormTitle').textContent = 'Tatili Güncelle';
        document.getElementById('holidaySubmitBtn').textContent = 'Güncelle';
        form.classList.remove('hidden');
        updateHolidayToggle();
        form.scrollIntoView({ behavior: 'smooth', block: 'center' });
    }

    function resetHolidayForm() {
        var form = document.getElementById('addForm');
        if (!form) return;
        form.reset();
        document.getElementById('holidayOriginalDate').value = '';
        document.getElementById('holidayFormTitle').textContent = 'Yeni Tatil';
        document.getElementById('holidaySubmitBtn').textContent = 'Kaydet';
    }
</script>
<?php endif; ?>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
