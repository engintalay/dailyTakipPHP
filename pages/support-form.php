<?php
/**
 * Destek & Talep - yeni talep formu
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isAdmin($currentUser);

$pageTitle = 'Yeni Destek Talebi';
$currentPath = 'pages/support-form.php';

$users = function_exists('getAllUsersGlobal') ? getAllUsersGlobal(true) : getAllUsers(true);
$modules = getSupportRequestModules();
$commonModules = array('Daily Notlar', 'Durum Takibi', 'Tatiller', 'Raporlar', 'Jira İşleri', 'Yetkilendirme', 'Katılım', 'Nöbet Takvimi', 'Ekip Takvimi');
$modules = array_values(array_unique(array_merge($commonModules, $modules)));
sort($modules);

include __DIR__ . '/../includes/header.php';
?>

<div class="max-w-4xl mx-auto space-y-5">
    <div class="flex items-center justify-between gap-3">
        <div>
            <h1 class="text-2xl font-bold">Yeni Destek Talebi</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">Hata, geliştirme, iyileştirme veya destek talebinizi detaylı şekilde iletin.</p>
        </div>
        <a href="<?php echo APP_URL; ?>pages/support.php" class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200">← Listeye dön</a>
    </div>

    <div id="formError" class="hidden p-3 rounded-lg border border-red-200 bg-red-50 text-sm text-red-700 dark:border-red-800 dark:bg-red-900/20 dark:text-red-300"></div>

    <form id="supportCreateForm" class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-5" enctype="multipart/form-data">
        <input type="hidden" name="action" value="create">
        <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Talep Türü <span class="text-red-500">*</span></label>
                <select name="type" id="type" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportTypeLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $value === 'BUG' ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Ortam</label>
                <select name="environment" id="environment" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportEnvironmentLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $value === 'TEST' ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
        </div>

        <div>
            <label class="block text-sm font-medium mb-1">Başlık <span class="text-red-500">*</span></label>
            <input type="text" name="title" id="title" required maxlength="255"
                   class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                   placeholder="Kısa ve net bir başlık">
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Modül</label>
                <input type="text" name="module" id="module" list="moduleList" maxlength="100"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                       placeholder="Örn. Daily Notlar">
                <datalist id="moduleList">
                    <?php foreach ($modules as $module): ?>
                    <option value="<?php echo escapeHtml($module); ?>"></option>
                    <?php endforeach; ?>
                </datalist>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Öncelik</label>
                <select name="priority" id="priority" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportPriorityLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $value === 'NORMAL' ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
        </div>

        <?php if ($isAdmin): ?>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4 p-4 rounded-lg bg-gray-50 dark:bg-gray-700/40 border border-gray-200 dark:border-gray-700">
            <div>
                <label class="block text-sm font-medium mb-1">Atanan Kişi</label>
                <select name="assignee_id" id="assignee_id" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Atanmadı</option>
                    <?php foreach ($users as $u): ?>
                    <option value="<?php echo escapeHtml($u['id']); ?>"><?php echo escapeHtml($u['name']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Son Tarih</label>
                <input type="date" name="due_date" id="due_date"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
        </div>
        <?php endif; ?>

        <div>
            <label class="block text-sm font-medium mb-1">Açıklama <span class="text-red-500">*</span></label>
            <textarea name="description" id="description" rows="4" required
                      class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                      placeholder="Talebi detaylı açıklayın"></textarea>
        </div>

        <div>
            <label class="block text-sm font-medium mb-1">Tekrar Adımları</label>
            <textarea name="steps_to_reproduce" id="steps_to_reproduce" rows="3"
                      class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                      placeholder="1. ...&#10;2. ...&#10;3. ..."></textarea>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Beklenen Sonuç</label>
                <textarea name="expected_result" id="expected_result" rows="2"
                          class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"></textarea>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Gerçekleşen Sonuç</label>
                <textarea name="actual_result" id="actual_result" rows="2"
                          class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"></textarea>
            </div>
        </div>

        <div>
            <label class="block text-sm font-medium mb-1">İş Kuralları / Kısıtlar</label>
            <textarea name="business_rules" id="business_rules" rows="2"
                      class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"></textarea>
        </div>

        <div>
            <label class="block text-sm font-medium mb-1">Kabul Kriterleri</label>
            <textarea name="acceptance_criteria" id="acceptance_criteria" rows="2"
                      class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"></textarea>
        </div>

        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">İlgili Dosyalar</label>
                <input type="text" name="related_files" id="related_files"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                       placeholder="Örn. pages/daily.php, includes/db.php">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Referans Linki</label>
                <input type="text" name="reference_link" id="reference_link"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                       placeholder="Jira anahtarı veya URL">
            </div>
        </div>

        <div>
            <label class="block text-sm font-medium mb-1">Ekran Görüntüleri / Ekler</label>
            <input type="file" name="attachments[]" id="attachments" multiple
                   accept=".jpg,.jpeg,.png,.gif,.webp,.pdf,image/jpeg,image/png,image/gif,image/webp,application/pdf"
                   class="block w-full text-sm text-gray-600 dark:text-gray-300">
            <p class="text-xs text-gray-500 dark:text-gray-400 mt-1">JPG, PNG, GIF, WEBP, PDF • Dosya başına en fazla 5 MB • En fazla 10 dosya</p>
        </div>

        <div class="flex items-center justify-end gap-3 pt-2">
            <a href="<?php echo APP_URL; ?>pages/support.php" class="px-4 py-2 text-sm text-gray-600 dark:text-gray-300 hover:text-gray-800 dark:hover:text-white">İptal</a>
            <button type="submit" id="submitBtn" class="px-5 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700 disabled:opacity-50">Talebi Oluştur</button>
        </div>
    </form>
</div>

<script>
(function() {
    var form = document.getElementById('supportCreateForm');
    var errorBox = document.getElementById('formError');
    var submitBtn = document.getElementById('submitBtn');

    form.addEventListener('submit', function(e) {
        e.preventDefault();
        errorBox.classList.add('hidden');
        submitBtn.disabled = true;
        submitBtn.textContent = 'Kaydediliyor...';

        var formData = new FormData(form);
        fetch('<?php echo APP_URL; ?>api/support.php', { method: 'POST', body: formData })
            .then(function(r) { return r.json(); })
            .then(function(data) {
                if (data && data.success && data.id) {
                    window.location.href = '<?php echo APP_URL; ?>pages/support-detail.php?id=' + encodeURIComponent(data.id);
                    return;
                }
                errorBox.textContent = (data && data.error) ? data.error : 'Talep oluşturulamadı.';
                errorBox.classList.remove('hidden');
                submitBtn.disabled = false;
                submitBtn.textContent = 'Talebi Oluştur';
            })
            .catch(function() {
                errorBox.textContent = 'Sunucuya bağlanılamadı.';
                errorBox.classList.remove('hidden');
                submitBtn.disabled = false;
                submitBtn.textContent = 'Talebi Oluştur';
            });
    });
})();
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
