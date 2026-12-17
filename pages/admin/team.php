<?php
/**
 * Ekip Yonetimi (KOORDINATOR ekrani)
 *
 * Koordinator buradan:
 *  - kendi ekibini gorur
 *  - sisteme kayitli programcilari ekibine ekler (varsa projeye de MEMBER olarak ekler)
 *  - yeni programci hesabi olusturur (otomatik ekibe + projeye eklenir)
 *  - ekibindeki kullanicilari yonetir (ekipten cikarir, projeden cikarir)
 *
 * Yalnizca aktif projede COORDINATOR rolunde olan kullanici girebilir.
 */
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireLogin();

$pageTitle = 'Ekip Yönetimi';
$currentPath = 'pages/admin/team.php';

if (!function_exists('db_pdo_get_coordinator_team')) {
    flash('error', 'Ekip yönetimi PostgreSQL backend ile mümkün.');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

// Aktif projede koordinator mu?
function team_is_coordinator($userId, $projectId) {
    $row = db_pdo_fetch(
        "SELECT id FROM project_members WHERE project_id = ? AND user_id = ? AND role = 'COORDINATOR'",
        array($projectId, $userId)
    );
    return (bool)$row;
}

// Kullanici herhangi bir projede (veya global olarak) KOORDINATOR mu?
// Koordinatorler baska koordinatorleri kendi ekibine/projesine ekleyemez.
function team_user_is_coordinator($userId) {
    $u = db_pdo_fetch(
        "SELECT global_role FROM users WHERE id = ?",
        array($userId)
    );
    if ($u && !empty($u['global_role']) && $u['global_role'] === 'COORDINATOR') {
        return true;
    }
    try {
        $row = db_pdo_fetch(
            "SELECT id FROM project_members WHERE user_id = ? AND role = 'COORDINATOR' LIMIT 1",
            array($userId)
        );
    } catch (Exception $e) {
        $row = null;
    }
    return (bool)$row;
}

$activeProjectId = isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : 0;

// Proje izolasyonu: baska projelerdeki kullanicilar uzerinde islem yapilamaz.
function team_is_project_member($userId, $projectId) {
    if (!$userId || !$projectId) return false;
    $row = db_pdo_fetch(
        "SELECT 1 AS ok FROM project_members WHERE project_id = ? AND user_id = ?",
        array($projectId, $userId)
    );
    return (bool)$row;
}

if (!team_is_coordinator($currentUser['id'], $activeProjectId)) {
    flash('error', 'Bu ekip yönetimi ekranına yalnızca proje koordinatörleri girebilir');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

/* --------------------------- POST islemleri --------------------------- */

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
    if (!verifyCsrfToken($csrf)) {
        flash('error', 'Güvenlik hatası, sayfayı yenileyin');
        header('Location: ' . APP_URL . 'pages/admin/team.php');
        exit;
    }

    $action = isset($_POST['action']) ? $_POST['action'] : '';
    $targetUserId = isset($_POST['user_id']) ? $_POST['user_id'] : '';

    if ($action === 'add_existing') {
        $target = $targetUserId ? getUserById($targetUserId) : null;
        if (!$target) {
            flash('error', 'Kullanıcı bulunamadı');
        } elseif (!team_is_project_member($targetUserId, $activeProjectId)) {
            flash('error', 'Kullanıcı seçili projede değil');
        } elseif (!empty($target['global_role']) && $target['global_role'] === 'SUPER_ADMIN') {
            // GORUNURLUK: super admin hesaplari koordinator listelerinde gorunmez
            flash('error', 'Kullanıcı bulunamadı');
        } elseif (team_user_is_coordinator($targetUserId)) {
            // KOORDINATOR baska bir koordinatoru ekibine/projesine ekleyemez
            flash('error', 'Koordinatör rolündeki kullanıcılar başka koordinatörlere eklenemez');
        } elseif (getUserType($target) !== 'PROGRAMMER') {
            flash('error', 'Yalnızca programcı kullanıcıları ekleyebilirsiniz');
        } elseif (isCoordinatorOf($currentUser['id'], $targetUserId)) {
            flash('error', 'Kullanıcı zaten ekibinizde');
        } else {
            // Baska bir koordinatorun ekibindeyse alinamaz (SUPER_ADMIN degistirebilir)
            $currentTeam = getUserCoordinator($targetUserId);
            if ($currentTeam && $currentTeam['coordinator_user_id'] !== $currentUser['id']) {
                flash('error', 'Bu kullanıcı ' . $currentTeam['name'] . ' ekibinde; başka koordinatöre bağlı');
            } else {
                try {
                    // Ekibi degilse once projeye ekle
                    $member = db_pdo_fetch(
                        "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                        array($activeProjectId, $targetUserId)
                    );
                    if (!$member) {
                        db_pdo_query(
                            "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, 'MEMBER')",
                            array($activeProjectId, $targetUserId)
                        );
                    }
                    db_pdo_set_user_coordinator($currentUser['id'], $targetUserId);
                    flash('success', 'Kullanıcı ekibinize eklendi');
                } catch (Exception $e) {
                    flash('error', 'Eklenemedi: ' . $e->getMessage());
                }
            }
        }
    } elseif ($action === 'add_to_project') {
        // Ekip uyesi ama projede degil: projeye MEMBER olarak ekle
        if (!team_is_project_member($targetUserId, $activeProjectId)) {
            flash('error', 'Kullanıcı seçili projede değil');
        } elseif (!isCoordinatorOf($currentUser['id'], $targetUserId)) {
            flash('error', 'Yalnızca kendi ekibinizdeki kullanıcıları projeye ekleyebilirsiniz');
        } elseif (team_user_is_coordinator($targetUserId)) {
            flash('error', 'Koordinatör rolündeki kullanıcılar projeye eklenemez');
        } else {
            try {
                $member = db_pdo_fetch(
                    "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                    array($activeProjectId, $targetUserId)
                );
                if ($member) {
                    flash('error', 'Kullanıcı zaten projede');
                } else {
                    db_pdo_query(
                        "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, 'MEMBER')",
                        array($activeProjectId, $targetUserId)
                    );
                    flash('success', 'Kullanıcı projeye eklendi');
                }
            } catch (Exception $e) {
                flash('error', 'Eklenemedi: ' . $e->getMessage());
            }
        }
    } elseif ($action === 'create_user') {
        $name = trim(isset($_POST['name']) ? $_POST['name'] : '');
        $email = strtolower(trim(isset($_POST['email']) ? $_POST['email'] : ''));
        $password = isset($_POST['password']) ? $_POST['password'] : '';

        if ($name === '' || $email === '' || $password === '') {
            flash('error', 'İsim, e-posta ve şifre gerekli');
        } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
            flash('error', 'Geçerli bir e-posta girin');
        } elseif (strlen($password) < 6) {
            flash('error', 'Şifre en az 6 karakter olmalı');
        } elseif (getUserByEmail($email)) {
            flash('error', 'Bu e-posta zaten kayıtlı');
        } else {
            try {
                $newId = generateId();
                // Yeni hesap: PROGRAMMER, global rol yok, rol projede MEMBER
                db_pdo_create_user($newId, $name, $email, passwordHash($password), null, 'PROGRAMMER');
                db_pdo_query(
                    "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, 'MEMBER')",
                    array($activeProjectId, $newId)
                );
                db_pdo_set_user_coordinator($currentUser['id'], $newId);
                flash('success', 'Yeni programcı oluşturuldu ve ekibinize eklendi');
            } catch (Exception $e) {
                flash('error', 'Kullanıcı oluşturulamadı: ' . $e->getMessage());
            }
        }
    } elseif ($action === 'remove_team') {
        // Yalnizca kendi ekibindeki ve aktif projedeki kullanicilar
        if (!team_is_project_member($targetUserId, $activeProjectId)) {
            flash('error', 'Kullanıcı seçili projede değil');
        } elseif (!isCoordinatorOf($currentUser['id'], $targetUserId)) {
            flash('error', 'Yalnızca kendi ekibinizdeki kullanıcıları çıkarabilirsiniz');
        } else {
            removeUserCoordinator($targetUserId);
            flash('success', 'Kullanıcı ekibinizden çıkarıldı (proje üyeliği duruyor)');
        }
    } elseif ($action === 'remove_project') {
        // Hem ekipten hem aktif projeden cikar (yalnizca aktif proje uyesi)
        if (!team_is_project_member($targetUserId, $activeProjectId)) {
            flash('error', 'Kullanıcı seçili projede değil');
        } elseif (!isCoordinatorOf($currentUser['id'], $targetUserId)) {
            flash('error', 'Yalnızca kendi ekibinizdeki kullanıcıları çıkarabilirsiniz');
        } else {
            try {
                db_pdo_query(
                    "DELETE FROM project_members WHERE project_id = ? AND user_id = ?",
                    array($activeProjectId, $targetUserId)
                );
                removeUserCoordinator($targetUserId);
                flash('success', 'Kullanıcı ekibinizden ve projeden çıkarıldı');
            } catch (Exception $e) {
                flash('error', 'Çıkarılamadı: ' . $e->getMessage());
            }
        }
    }

    header('Location: ' . APP_URL . 'pages/admin/team.php');
    exit;
}

/* ----------------------------- veriler ----------------------------- */

// Aktif projenin uyeleri — tum islemler bu projeyle sinirlidir.
$projectMemberIds = array();
$rows = db_pdo_fetchAll(
    "SELECT user_id FROM project_members WHERE project_id = ?",
    array($activeProjectId)
);
foreach ($rows as $r) {
    $projectMemberIds[$r['user_id']] = true;
}

$team = db_pdo_get_coordinator_team($currentUser['id']);
// GORUNURLUK: koordinator kendi ekip listesinde super admin hesap goremez
$team = array_values(array_filter($team, function ($t) {
    return empty($t['global_role']) || $t['global_role'] !== 'SUPER_ADMIN';
}));
// PROJE IZOLASYONU: ekip baglantisi global olsa da baska projelerdeki
// kullanicilar bu ekranda gorunmez ve uzerlerinde islem yapilamaz.
$team = array_values(array_filter($team, function ($t) use ($projectMemberIds) {
    return isset($projectMemberIds[$t['id']]);
}));
$teamIds = array();
foreach ($team as $t) {
    $teamIds[$t['id']] = true;
}

// Ekip uyesi olmayan, aktif projedeki PROGRAMMER kullanicilar (ekleme adaylari)
// GORUNURLUK: super admin hesaplari listelenmez.
// YETKI: baska koordinatorler listelenmez (eklenemezler).
$addCandidates = array();
foreach (db_pdo_get_all_users(true) as $u) {
    if (!isset($projectMemberIds[$u['id']])) continue;
    if (isset($teamIds[$u['id']])) continue;
    if ($u['id'] === $currentUser['id']) continue;
    if (!empty($u['global_role']) && $u['global_role'] === 'SUPER_ADMIN') continue;
    if (getUserType($u) !== 'PROGRAMMER') continue;
    if (team_user_is_coordinator($u['id'])) continue;
    $addCandidates[] = $u;
}

include __DIR__ . '/../../includes/header.php';
?>

<div class="space-y-6">
    <div class="flex items-center justify-between">
        <div>
            <h1 class="text-2xl font-bold">Ekip Yönetimi</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">
                Seçili projedeki ekibinizde <?php echo count($team); ?> kişi var. Diğer projelerinizdeki kullanıcılar burada görünmez.
            </p>
        </div>
    </div>

    <!-- Ekip listesi -->
    <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5">
        <h2 class="font-semibold mb-4">👥 Ekibim</h2>
        <?php if (empty($team)): ?>
        <p class="text-sm text-gray-500 dark:text-gray-400">Henüz ekibinizde kimse yok. Aşağıdan programcı ekleyin veya yeni hesap oluşturun.</p>
        <?php else: ?>
        <div class="overflow-x-auto">
            <table class="w-full text-sm">
                <thead class="bg-gray-50 dark:bg-gray-700/50">
                    <tr>
                        <th class="text-left p-3 font-medium">İsim</th>
                        <th class="text-left p-3 font-medium">E-posta</th>
                        <th class="text-left p-3 font-medium">Tip</th>
                        <th class="text-left p-3 font-medium">Durum</th>
                        <th class="text-left p-3 font-medium">Projede</th>
                        <th class="text-right p-3 font-medium">İşlem</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($team as $t): ?>
                    <tr class="border-t border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700/50">
                        <td class="p-3 font-medium"><?php echo escapeHtml($t['name']); ?></td>
                        <td class="p-3 text-gray-500 dark:text-gray-400"><?php echo escapeHtml($t['email']); ?></td>
                        <td class="p-3">
                            <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-indigo-100 text-indigo-700 dark:bg-indigo-900/30 dark:text-indigo-400">
                                <?php echo escapeHtml(getUserTypeLabel(getUserType($t))); ?>
                            </span>
                        </td>
                        <td class="p-3">
                            <?php if (!empty($t['is_active'])): ?>
                            <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-emerald-100 text-emerald-700 dark:bg-emerald-900/30 dark:text-emerald-400">Aktif</span>
                            <?php else: ?>
                            <span class="text-xs px-2 py-0.5 rounded-full font-medium bg-red-100 text-red-700 dark:bg-red-900/30 dark:text-red-400">Pasif</span>
                            <?php endif; ?>
                        </td>
                        <td class="p-3">
                            <?php if (isset($projectMemberIds[$t['id']])): ?>
                            <span class="text-xs text-gray-500 dark:text-gray-400">Evet</span>
                            <?php else: ?>
                            <span class="text-xs text-amber-600 dark:text-amber-400">Hayır</span>
                            <?php endif; ?>
                        </td>
                        <td class="p-3 text-right space-x-1">
                            <?php if (!isset($projectMemberIds[$t['id']])): ?>
                            <form method="POST" style="display:inline">
                                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                <input type="hidden" name="action" value="add_to_project">
                                <input type="hidden" name="user_id" value="<?php echo escapeHtml($t['id']); ?>">
                                <button type="submit" class="text-xs px-2 py-1 rounded-lg bg-emerald-600 text-white hover:bg-emerald-700">Projeye Ekle</button>
                            </form>
                            <?php endif; ?>
                            <form method="POST" style="display:inline" onsubmit="return confirm('Kullanıcı ekibinizden çıkarılsın mı? Proje üyeliği kalır.');">
                                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                <input type="hidden" name="action" value="remove_team">
                                <input type="hidden" name="user_id" value="<?php echo escapeHtml($t['id']); ?>">
                                <button type="submit" class="text-xs px-2 py-1 rounded-lg text-amber-600 hover:bg-amber-50 dark:hover:bg-amber-900/20">Ekipten Çıkar</button>
                            </form>
                            <form method="POST" style="display:inline" onsubmit="return confirm('Kullanıcı hem ekibinizden hem projeden çıkarılsın mı?');">
                                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                <input type="hidden" name="action" value="remove_project">
                                <input type="hidden" name="user_id" value="<?php echo escapeHtml($t['id']); ?>">
                                <button type="submit" class="text-xs px-2 py-1 rounded-lg text-red-600 hover:bg-red-50 dark:hover:bg-red-900/20">Projeden Çıkar</button>
                            </form>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                </tbody>
            </table>
        </div>
        <?php endif; ?>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-2 gap-6">
        <!-- Mevcut kullanicidan ekle -->
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5">
            <h2 class="font-semibold mb-1">➕ Programcı Ekle</h2>
            <p class="text-xs text-gray-400 mb-4">
                Yalnızca seçili projedeki programcıları ekibinize ekleyebilirsiniz.
                Başka koordinatöre bağlı kullanıcılar listelenmez.
            </p>
            <?php if (empty($addCandidates)): ?>
            <p class="text-sm text-gray-500 dark:text-gray-400">Ekleyebileceğiniz uygun programcı yok.</p>
            <?php else: ?>
            <form method="POST" class="flex items-end gap-3">
                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                <input type="hidden" name="action" value="add_existing">
                <div class="flex-1">
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Programcı seçin</label>
                    <select name="user_id" required class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                        <option value="">— kullanıcı seçin —</option>
                        <?php foreach ($addCandidates as $u): ?>
                        <option value="<?php echo escapeHtml($u['id']); ?>"><?php echo escapeHtml($u['name'] . ' (' . $u['email'] . ')'); ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <button type="submit" class="px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg">Ekibe Ekle</button>
            </form>
            <?php endif; ?>
        </div>

        <!-- Yeni kullanici olustur -->
        <div class="bg-white dark:bg-gray-800 border border-gray-200 dark:border-gray-700 rounded-xl p-5">
            <h2 class="font-semibold mb-1">🆕 Yeni Programcı Oluştur</h2>
            <p class="text-xs text-gray-400 mb-4">
                Yeni hesap açılır (tipi Programcı, rolü projede Kullanıcı), seçili projeye ve ekibinize eklenir.
            </p>
            <form method="POST" class="space-y-3">
                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                <input type="hidden" name="action" value="create_user">
                <div>
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">İsim</label>
                    <input type="text" name="name" required placeholder="Ad Soyad"
                           class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                </div>
                <div>
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">E-posta</label>
                    <input type="email" name="email" required placeholder="eposta@ornek.com"
                           class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                </div>
                <div>
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Şifre (en az 6)</label>
                    <input type="password" name="password" required minlength="6"
                           class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                </div>
                <button type="submit" class="w-full px-4 py-2 text-sm font-medium text-white bg-emerald-600 hover:bg-emerald-700 rounded-lg">Oluştur ve Ekibe Ekle</button>
            </form>
        </div>
    </div>
</div>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
