<?php
/**
 * Destek & Talep - talep detayı
 * PHP 5.3 compatible
 */
require_once __DIR__ . '/../includes/config.php';
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isAdmin($currentUser);

$requestId = isset($_GET['id']) ? trim($_GET['id']) : '';
$request = $requestId !== '' ? getSupportRequestById($requestId) : null;

$pageTitle = $request ? ('Talep: ' . $request['title']) : 'Talep Bulunamadı';
$currentPath = 'pages/support-detail.php';

if (!$request) {
    include __DIR__ . '/../includes/header.php';
    ?>
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-8 text-center space-y-3">
        <p class="text-gray-600 dark:text-gray-300">Talep bulunamadı veya bu projeye ait değil.</p>
        <a href="<?php echo APP_URL; ?>pages/support.php" class="inline-block px-4 py-2 bg-blue-600 text-white rounded-lg text-sm hover:bg-blue-700">Listeye dön</a>
    </div>
    <?php
    include __DIR__ . '/../includes/footer.php';
    exit;
}

$comments = getSupportRequestComments($request['id']);
$attachments = getSupportRequestAttachments($request['id']);
$users = function_exists('getAllUsersGlobal') ? getAllUsersGlobal(true) : getAllUsers(true);

$canEdit = canEditSupportRequest($request, $currentUser);
$canManage = canManageSupportRequest($request, $currentUser);
$canDelete = canDeleteSupportRequest($request, $currentUser);

$modules = getSupportRequestModules();
$commonModules = array('Daily Notlar', 'Durum Takibi', 'Tatiller', 'Raporlar', 'Jira İşleri', 'Yetkilendirme', 'Katılım', 'Nöbet Takvimi', 'Ekip Takvimi');
$modules = array_values(array_unique(array_merge($commonModules, $modules)));
sort($modules);

$brief = buildSupportAiBrief($request, $attachments);

include __DIR__ . '/../includes/header.php';
?>

<div class="max-w-5xl mx-auto space-y-5" data-request-id="<?php echo escapeHtml($request['id']); ?>">
    <div class="flex items-center justify-between gap-3">
        <a href="<?php echo APP_URL; ?>pages/support.php" class="text-sm text-gray-500 hover:text-gray-700 dark:text-gray-400 dark:hover:text-gray-200">← Destek &amp; Talep listesi</a>
        <div class="flex items-center gap-2">
            <button type="button" id="copyBriefBtn" class="px-3 py-1.5 text-xs font-medium rounded-lg border border-gray-300 dark:border-gray-600 text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">📋 AI Brief Kopyala</button>
            <a href="<?php echo APP_URL; ?>api/support-brief.php?id=<?php echo urlencode($request['id']); ?>" class="px-3 py-1.5 text-xs font-medium rounded-lg border border-gray-300 dark:border-gray-600 text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">⬇ Markdown İndir</a>
        </div>
    </div>

    <div id="actionMessage" class="hidden p-3 rounded-lg border text-sm"></div>

    <!-- Özet -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <div class="flex flex-wrap items-start justify-between gap-4">
            <div class="min-w-0 flex-1">
                <div class="flex flex-wrap items-center gap-2">
                    <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportTypeBadgeClass($request['type']); ?>">
                        <?php echo escapeHtml(getSupportTypeLabel($request['type'])); ?>
                    </span>
                    <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportStatusBadgeClass($request['status']); ?>">
                        <?php echo escapeHtml(getSupportStatusLabel($request['status'])); ?>
                    </span>
                    <span class="text-xs px-2 py-0.5 rounded-full font-medium <?php echo getSupportPriorityBadgeClass($request['priority']); ?>">
                        <?php echo escapeHtml(getSupportPriorityLabel($request['priority'])); ?>
                    </span>
                    <span class="text-xs text-gray-400 dark:text-gray-500 font-mono"><?php echo escapeHtml($request['id']); ?></span>
                </div>
                <h1 class="text-2xl font-bold mt-2 break-words"><?php echo escapeHtml($request['title']); ?></h1>
            </div>
            <?php if ($canEdit || $canDelete): ?>
            <div class="flex flex-wrap items-center gap-2">
                <?php if ($canEdit): ?>
                <button type="button" id="toggleEditBtn" class="px-3 py-1.5 text-xs font-medium rounded-lg border border-gray-300 dark:border-gray-600 text-gray-700 dark:text-gray-200 hover:bg-gray-100 dark:hover:bg-gray-700">✏️ Düzenle</button>
                <?php endif; ?>
                <?php if ($canDelete): ?>
                <button type="button" id="deleteRequestBtn" class="px-3 py-1.5 text-xs font-medium rounded-lg border border-red-300 dark:border-red-800 text-red-600 dark:text-red-400 hover:bg-red-50 dark:hover:bg-red-900/20">🗑 Sil</button>
                <?php endif; ?>
            </div>
            <?php endif; ?>
        </div>

        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-3 text-sm">
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Modül</div>
                <div class="font-medium mt-0.5"><?php echo !empty($request['module']) ? escapeHtml($request['module']) : '—'; ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Ortam</div>
                <div class="font-medium mt-0.5"><?php echo escapeHtml(getSupportEnvironmentLabel($request['environment'])); ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Bildiren</div>
                <div class="font-medium mt-0.5"><?php echo escapeHtml($request['reporter_name']); ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Atanan</div>
                <div class="font-medium mt-0.5"><?php echo !empty($request['assignee_name']) ? escapeHtml($request['assignee_name']) : 'Atanmadı'; ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Oluşturma</div>
                <div class="font-medium mt-0.5"><?php echo escapeHtml(formatDateTime($request['created_at'])); ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Güncelleme</div>
                <div class="font-medium mt-0.5"><?php echo escapeHtml(formatDateTime($request['updated_at'])); ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Son Tarih</div>
                <div class="font-medium mt-0.5"><?php echo !empty($request['due_date']) ? escapeHtml(formatDateShort($request['due_date'])) : '—'; ?></div>
            </div>
            <div class="p-3 rounded-lg bg-gray-50 dark:bg-gray-700/40">
                <div class="text-xs text-gray-500 dark:text-gray-400">Çözüm Tarihi</div>
                <div class="font-medium mt-0.5"><?php echo !empty($request['resolved_at']) ? escapeHtml(formatDateTime($request['resolved_at'])) : '—'; ?></div>
            </div>
        </div>

        <?php if (!empty($request['reference_link'])): ?>
        <div>
            <div class="text-xs font-semibold uppercase text-gray-400 mb-1">Referans Linki</div>
            <?php echo renderSupportReferenceLinks($request['reference_link']); ?>
        </div>
        <?php endif; ?>
    </div>

    <!-- Düzenleme formu -->
    <?php if ($canEdit): ?>
    <form id="editForm" class="hidden bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <h2 class="font-semibold">Talebi Düzenle</h2>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Tür</label>
                <select name="type" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportTypeLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $request['type'] === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Ortam</label>
                <select name="environment" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportEnvironmentLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $request['environment'] === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Başlık</label>
            <input type="text" name="title" value="<?php echo escapeHtml($request['title']); ?>" required maxlength="255"
                   class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Modül</label>
            <input type="text" name="module" list="detailModuleList" value="<?php echo escapeHtml($request['module']); ?>" maxlength="100"
                   class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            <datalist id="detailModuleList">
                <?php foreach ($modules as $module): ?>
                <option value="<?php echo escapeHtml($module); ?>"></option>
                <?php endforeach; ?>
            </datalist>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Açıklama</label>
            <textarea name="description" rows="4" required class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['description']); ?></textarea>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Tekrar Adımları</label>
            <textarea name="steps_to_reproduce" rows="3" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['steps_to_reproduce']); ?></textarea>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Beklenen Sonuç</label>
                <textarea name="expected_result" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['expected_result']); ?></textarea>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Gerçekleşen Sonuç</label>
                <textarea name="actual_result" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['actual_result']); ?></textarea>
            </div>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">İş Kuralları / Kısıtlar</label>
            <textarea name="business_rules" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['business_rules']); ?></textarea>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Kabul Kriterleri</label>
            <textarea name="acceptance_criteria" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"><?php echo escapeHtml($request['acceptance_criteria']); ?></textarea>
        </div>
        <div class="grid grid-cols-1 md:grid-cols-2 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">İlgili Dosyalar</label>
                <input type="text" name="related_files" value="<?php echo escapeHtml($request['related_files']); ?>"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Referans Linki</label>
                <input type="text" name="reference_link" value="<?php echo escapeHtml($request['reference_link']); ?>"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
        </div>
        <div class="flex items-center justify-end gap-3">
            <button type="button" id="cancelEditBtn" class="px-4 py-2 text-sm text-gray-600 dark:text-gray-300">Vazgeç</button>
            <button type="submit" class="px-5 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">Kaydet</button>
        </div>
    </form>
    <?php endif; ?>

    <!-- Yönetici takip paneli -->
    <?php if ($canManage): ?>
    <form id="manageForm" class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <h2 class="font-semibold">Durum &amp; Atama</h2>
        <div class="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-4 gap-4">
            <div>
                <label class="block text-sm font-medium mb-1">Durum</label>
                <select name="status" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportStatusLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $request['status'] === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Öncelik</label>
                <select name="priority" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <?php foreach (getSupportPriorityLabels() as $value => $label): ?>
                    <option value="<?php echo escapeHtml($value); ?>" <?php echo $request['priority'] === $value ? 'selected' : ''; ?>><?php echo escapeHtml($label); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Atanan Kişi</label>
                <select name="assignee_id" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
                    <option value="">Atanmadı</option>
                    <?php foreach ($users as $u): ?>
                    <option value="<?php echo escapeHtml($u['id']); ?>" <?php echo $request['assignee_id'] === $u['id'] ? 'selected' : ''; ?>><?php echo escapeHtml($u['name']); ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div>
                <label class="block text-sm font-medium mb-1">Son Tarih</label>
                <input type="date" name="due_date" value="<?php echo escapeHtml($request['due_date']); ?>"
                       class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm">
            </div>
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Çözüm Notu</label>
            <textarea name="resolution_note" rows="2" class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                      placeholder="Çözüm veya ret gerekçesi"><?php echo escapeHtml($request['resolution_note']); ?></textarea>
        </div>
        <div class="flex justify-end">
            <button type="submit" class="px-5 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">Durumu Güncelle</button>
        </div>
    </form>
    <?php endif; ?>

    <!-- Detay alanları -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <?php
        $detailSections = array(
            'Açıklama' => $request['description'],
            'Tekrar Adımları' => $request['steps_to_reproduce'],
            'Beklenen Sonuç' => $request['expected_result'],
            'Gerçekleşen Sonuç' => $request['actual_result'],
            'İş Kuralları / Kısıtlar' => $request['business_rules'],
            'Kabul Kriterleri' => $request['acceptance_criteria'],
            'İlgili Dosyalar' => $request['related_files'],
            'Çözüm Notu' => $request['resolution_note']
        );
        $renderedAny = false;
        foreach ($detailSections as $heading => $value):
            if (trim((string)$value) === '') continue;
            $renderedAny = true;
        ?>
        <div>
            <h2 class="text-xs font-semibold uppercase text-gray-400 dark:text-gray-500 mb-1"><?php echo escapeHtml($heading); ?></h2>
            <div class="text-sm text-gray-800 dark:text-gray-200 whitespace-pre-wrap break-words"><?php echo escapeHtml($value); ?></div>
        </div>
        <?php endforeach; ?>
        <?php if (!$renderedAny): ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Detay bilgisi girilmemiş.</p>
        <?php endif; ?>
    </div>

    <!-- Ekler -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <div class="flex items-center justify-between gap-3">
            <h2 class="font-semibold">Ekler (<?php echo count($attachments); ?>)</h2>
        </div>

        <?php if (!empty($attachments)): ?>
        <div class="grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-3 gap-3">
            <?php foreach ($attachments as $att):
                $isImage = strpos($att['mime_type'], 'image/') === 0;
                $attUrl = APP_URL . 'api/support-attachment.php?id=' . urlencode($att['id']);
                $canDelAtt = canDeleteSupportAttachment($att, $request, $currentUser);
            ?>
            <div class="border border-gray-200 dark:border-gray-700 rounded-lg overflow-hidden bg-gray-50 dark:bg-gray-700/30">
                <?php if ($isImage): ?>
                <a href="<?php echo escapeHtml($attUrl); ?>" target="_blank" rel="noopener">
                    <img src="<?php echo escapeHtml($attUrl); ?>" alt="<?php echo escapeHtml($att['file_name']); ?>" class="w-full h-40 object-contain bg-gray-100 dark:bg-gray-900">
                </a>
                <?php else: ?>
                <a href="<?php echo escapeHtml($attUrl); ?>" target="_blank" rel="noopener" class="flex items-center justify-center h-40 text-4xl bg-gray-100 dark:bg-gray-900">📄</a>
                <?php endif; ?>
                <div class="p-2 text-xs space-y-1">
                    <a href="<?php echo escapeHtml($attUrl); ?>" target="_blank" rel="noopener" class="block font-medium text-blue-600 dark:text-blue-400 hover:underline truncate"><?php echo escapeHtml($att['file_name']); ?></a>
                    <div class="flex items-center justify-between gap-2 text-gray-500 dark:text-gray-400">
                        <span><?php echo escapeHtml(formatFileSize((int)$att['file_size'])); ?><?php echo !empty($att['uploaded_by_name']) ? ' • ' . escapeHtml($att['uploaded_by_name']) : ''; ?></span>
                        <?php if ($canDelAtt): ?>
                        <button type="button" class="delete-attachment-btn text-red-500 hover:text-red-700" data-attachment-id="<?php echo escapeHtml($att['id']); ?>" title="Eki sil">🗑</button>
                        <?php endif; ?>
                    </div>
                </div>
            </div>
            <?php endforeach; ?>
        </div>
        <?php else: ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Henüz ek yok.</p>
        <?php endif; ?>

        <?php if ($canEdit): ?>
        <form id="uploadForm" class="flex flex-wrap items-end gap-3 pt-2 border-t border-gray-200 dark:border-gray-700">
            <div class="flex-1 min-w-[220px]">
                <label class="block text-sm font-medium mb-1">Ek / Ekran Görüntüsü Ekle</label>
                <input type="file" name="attachments[]" multiple accept=".jpg,.jpeg,.png,.gif,.webp,.pdf,image/jpeg,image/png,image/gif,image/webp,application/pdf"
                       class="block w-full text-sm text-gray-600 dark:text-gray-300">
            </div>
            <button type="submit" class="px-4 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">Yükle</button>
        </form>
        <?php endif; ?>
    </div>

    <!-- Yorumlar -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5 space-y-4">
        <h2 class="font-semibold">Geçmiş &amp; Yorumlar (<?php echo count($comments); ?>)</h2>

        <?php if (empty($comments)): ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Henüz yorum veya işlem geçmişi yok.</p>
        <?php else: ?>
        <div class="space-y-3">
            <?php foreach ($comments as $c):
                $isSystem = !empty($c['comment_type']) && $c['comment_type'] !== 'COMMENT';
                $commentText = isset($c['comment']) ? (string)$c['comment'] : '';
                $isAgent = (strpos($commentText, '(Agent API)') !== false) || (strpos($commentText, '(AI Coding Agent)') !== false) || (strpos($commentText, 'AI Coding Agent') !== false);
                $displayName = $isAgent ? 'AI Coding Agent' : (isset($c['user_name']) ? $c['user_name'] : '');
                $avatarChar = $isAgent ? 'AI' : (function_exists('mb_substr') ? mb_substr($displayName, 0, 1, 'UTF-8') : substr($displayName, 0, 1));
            ?>
            <div class="flex gap-3">
                <div class="w-8 h-8 rounded-full flex items-center justify-center <?php echo $isAgent ? 'text-[10px]' : 'text-xs'; ?> font-semibold shrink-0 <?php echo $isAgent ? 'bg-violet-100 text-violet-700 dark:bg-violet-900/40 dark:text-violet-300' : ($isSystem ? 'bg-gray-100 text-gray-500 dark:bg-gray-700 dark:text-gray-300' : 'bg-blue-100 text-blue-700 dark:bg-blue-900/40 dark:text-blue-300'); ?>">
                    <?php echo ($isSystem && !$isAgent) ? '⚙' : escapeHtml($avatarChar); ?>
                </div>
                <div class="flex-1 min-w-0 rounded-lg p-3 <?php echo $isAgent ? 'bg-violet-50 dark:bg-violet-900/10 border border-violet-100 dark:border-violet-900/30' : ($isSystem ? 'bg-gray-50 dark:bg-gray-700/30 border border-gray-200 dark:border-gray-700' : 'bg-blue-50 dark:bg-blue-900/20 border border-blue-100 dark:border-blue-900/40'); ?>">
                    <div class="flex flex-wrap items-center justify-between gap-2 text-xs text-gray-500 dark:text-gray-400">
                        <span class="flex items-center gap-2">
                            <span class="font-medium text-gray-700 dark:text-gray-200"><?php echo escapeHtml($displayName); ?></span>
                            <?php if ($isAgent): ?><span class="px-1.5 py-0.5 rounded bg-violet-100 text-violet-700 dark:bg-violet-900/30 dark:text-violet-300">Otomasyon</span><?php endif; ?>
                        </span>
                        <span><?php echo escapeHtml(formatDateTime($c['created_at'])); ?></span>
                    </div>
                    <div class="text-sm mt-1 whitespace-pre-wrap break-words"><?php echo escapeHtml($commentText); ?></div>
                </div>
            </div>
            <?php endforeach; ?>
        </div>
        <?php endif; ?>

        <form id="commentForm" class="pt-3 border-t border-gray-200 dark:border-gray-700 space-y-2">
            <label class="block text-sm font-medium">Yorum Ekle</label>
            <textarea name="comment" rows="3" required maxlength="5000"
                      class="w-full px-3 py-2 border border-gray-300 dark:border-gray-600 rounded-lg bg-white dark:bg-gray-700 text-sm"
                      placeholder="Yorumunuzu yazın..."></textarea>
            <div class="flex justify-end">
                <button type="submit" class="px-5 py-2 bg-blue-600 text-white rounded-lg text-sm font-medium hover:bg-blue-700">Yorum Gönder</button>
            </div>
        </form>
    </div>
</div>

<textarea id="briefText" class="hidden" readonly><?php echo escapeHtml($brief); ?></textarea>

<script>
(function() {
    var requestId = <?php echo json_encode($request['id']); ?>;
    var csrfToken = <?php echo json_encode($csrfToken); ?>;
    var apiUrl = '<?php echo APP_URL; ?>api/support.php';
    var msgBox = document.getElementById('actionMessage');

    function showMessage(text, type) {
        msgBox.textContent = text;
        msgBox.className = 'p-3 rounded-lg border text-sm ' + (type === 'error'
            ? 'border-red-200 bg-red-50 text-red-700 dark:border-red-800 dark:bg-red-900/20 dark:text-red-300'
            : 'border-emerald-200 bg-emerald-50 text-emerald-700 dark:border-emerald-800 dark:bg-emerald-900/20 dark:text-emerald-300');
    }

    function postData(formData, onSuccess) {
        fetch(apiUrl, { method: 'POST', body: formData })
            .then(function(r) { return r.json(); })
            .then(function(data) {
                if (data && data.success) {
                    if (onSuccess) onSuccess(data);
                    else window.location.reload();
                    return;
                }
                showMessage((data && data.error) ? data.error : 'İşlem başarısız.', 'error');
            })
            .catch(function() {
                showMessage('Sunucuya bağlanılamadı.', 'error');
            });
    }

    var editForm = document.getElementById('editForm');
    var toggleEditBtn = document.getElementById('toggleEditBtn');
    var cancelEditBtn = document.getElementById('cancelEditBtn');
    if (editForm && toggleEditBtn) {
        toggleEditBtn.addEventListener('click', function() {
            editForm.classList.toggle('hidden');
        });
    }
    if (editForm && cancelEditBtn) {
        cancelEditBtn.addEventListener('click', function() {
            editForm.classList.add('hidden');
        });
    }
    if (editForm) {
        editForm.addEventListener('submit', function(e) {
            e.preventDefault();
            var fd = new FormData(editForm);
            fd.append('action', 'update');
            fd.append('request_id', requestId);
            fd.append('csrf_token', csrfToken);
            postData(fd, function() { window.location.reload(); });
        });
    }

    var manageForm = document.getElementById('manageForm');
    if (manageForm) {
        manageForm.addEventListener('submit', function(e) {
            e.preventDefault();
            var fd = new FormData(manageForm);
            fd.append('action', 'manage');
            fd.append('request_id', requestId);
            fd.append('csrf_token', csrfToken);
            postData(fd, function() { window.location.reload(); });
        });
    }

    var commentForm = document.getElementById('commentForm');
    if (commentForm) {
        commentForm.addEventListener('submit', function(e) {
            e.preventDefault();
            var fd = new FormData(commentForm);
            fd.append('action', 'comment');
            fd.append('request_id', requestId);
            fd.append('csrf_token', csrfToken);
            postData(fd, function() { window.location.reload(); });
        });
    }

    var uploadForm = document.getElementById('uploadForm');
    if (uploadForm) {
        uploadForm.addEventListener('submit', function(e) {
            e.preventDefault();
            var fd = new FormData(uploadForm);
            fd.append('action', 'upload_attachments');
            fd.append('request_id', requestId);
            fd.append('csrf_token', csrfToken);
            postData(fd, function() { window.location.reload(); });
        });
    }

    var delButtons = document.querySelectorAll('.delete-attachment-btn');
    for (var i = 0; i < delButtons.length; i++) {
        delButtons[i].addEventListener('click', function() {
            if (!confirm('Bu ek silinsin mi?')) return;
            var fd = new FormData();
            fd.append('action', 'delete_attachment');
            fd.append('attachment_id', this.getAttribute('data-attachment-id'));
            fd.append('csrf_token', csrfToken);
            postData(fd, function() { window.location.reload(); });
        });
    }

    var deleteRequestBtn = document.getElementById('deleteRequestBtn');
    if (deleteRequestBtn) {
        deleteRequestBtn.addEventListener('click', function() {
            if (!confirm('Bu talep ve tüm ekleri kalıcı olarak silinsin mi?')) return;
            var fd = new FormData();
            fd.append('action', 'delete');
            fd.append('request_id', requestId);
            fd.append('csrf_token', csrfToken);
            postData(fd, function() {
                window.location.href = '<?php echo APP_URL; ?>pages/support.php';
            });
        });
    }

    var copyBriefBtn = document.getElementById('copyBriefBtn');
    var briefText = document.getElementById('briefText');
    if (copyBriefBtn && briefText) {
        copyBriefBtn.addEventListener('click', function() {
            var text = briefText.value;
            function fallbackCopy() {
                briefText.classList.remove('hidden');
                briefText.select();
                var ok = false;
                try { ok = document.execCommand('copy'); } catch (err) { ok = false; }
                briefText.classList.add('hidden');
                showMessage(ok ? 'AI brief panoya kopyalandı.' : 'Kopyalama başarısız; metni seçip kopyalayın.', ok ? 'success' : 'error');
            }
            if (navigator.clipboard && navigator.clipboard.writeText) {
                navigator.clipboard.writeText(text).then(function() {
                    showMessage('AI brief panoya kopyalandı.', 'success');
                }, fallbackCopy);
            } else {
                fallbackCopy();
            }
        });
    }
})();
</script>

<?php include __DIR__ . '/../includes/footer.php'; ?>
