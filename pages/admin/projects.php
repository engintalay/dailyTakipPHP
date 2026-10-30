<?php
/**
 * Admin Projects & Members Management page (v2 multi-project)
 */
require_once __DIR__ . '/../../includes/config.php';
require_once __DIR__ . '/../../includes/auth.php';
require_once __DIR__ . '/../../includes/models.php';

$currentUser = requireLogin();
$isAdmin = isSuperAdmin($currentUser); // SUPER_ADMIN: tum yetkiler
$myCoordinatorProjects = getCoordinatorProjects($currentUser['id']);

// Proje geneli yonetim yalnizca SUPER_ADMIN.
// KOORDINATOR kendi ekip yonetimi ekranina yonlendirilir.
if (!$isAdmin) {
    if (!empty($myCoordinatorProjects)) {
        header('Location: ' . APP_URL . 'pages/admin/team.php');
    } else {
        header('Location: ' . APP_URL . 'index.php');
    }
    exit;
}

$pageTitle = 'Proje Yönetimi';
$currentPath = 'pages/admin/projects.php';

if (!function_exists('db_pdo_get_all_projects')) {
    flash('error', 'Proje yönetimi PostgreSQL backend ile mümkün.');
    header('Location: ' . APP_URL . 'index.php');
    exit;
}

// Kullanicinin koordinator oldugu proje id'leri (koordinator icin yetki siniri)
$myCoordProjectIds = array();
foreach ($myCoordinatorProjects as $p) {
    $myCoordProjectIds[(int)$p['id']] = true;
}

function pm_canManageProject($projectId, $isSuper, $coordIds) {
    if ($isSuper) return true;
    return isset($coordIds[(int)$projectId]);
}

// Handle form submissions
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $csrf = isset($_POST['csrf_token']) ? $_POST['csrf_token'] : '';
    if (verifyCsrfToken($csrf)) {
        $action = isset($_POST['action']) ? $_POST['action'] : '';

        if ($action === 'create_project') {
            if (!$isAdmin) {
                http_response_code(403);
                exit('Bu işlem için yetkiniz yok.');
            }
            $name = trim(isset($_POST['name']) ? $_POST['name'] : '');
            $slug = strtolower(trim(isset($_POST['slug']) ? $_POST['slug'] : ''));
            if ($slug === '') {
                $slug = preg_replace('/[^a-z0-9]+/', '-', strtolower(iconv('UTF-8', 'ASCII//TRANSLIT', $name)));
                $slug = trim($slug, '-');
            }
            if ($name === '' || $slug === '') {
                flash('error', 'Proje adı gerekli');
            } else {
                try {
                    $existing = db_pdo_get_project_by_slug($slug);
                    if ($existing) {
                        flash('error', 'Bu slug zaten kullanılıyor: ' . $slug);
                    } else {
                        db_pdo_create_project($name, $slug);
                        flash('success', 'Proje oluşturuldu: ' . $name);
                    }
                } catch (Exception $e) {
                    flash('error', 'Proje oluşturulamadı: ' . $e->getMessage());
                }
            }
        } elseif ($action === 'toggle_project') {
            if (!$isAdmin) {
                http_response_code(403);
                exit('Bu işlem için yetkiniz yok.');
            }
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            if ($projectId > 0) {
                db_pdo_update_project($projectId, array('is_active' => !isset($_POST['keep'])));
                flash('success', 'Proje durumu güncellendi');
            }
        } elseif ($action === 'add_member') {
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            $userId = isset($_POST['user_id']) ? $_POST['user_id'] : '';
            $role = isset($_POST['role']) ? $_POST['role'] : 'MEMBER';
            $validRoles = array('PROJECT_MANAGER', 'COORDINATOR', 'MEMBER', 'VIEWER');
            if (!in_array($role, $validRoles, true)) $role = 'MEMBER';

            if (!pm_canManageProject($projectId, $isAdmin, $myCoordProjectIds)) {
                flash('error', 'Bu projede üye yönetemezsiniz');
            } elseif ($projectId <= 0 || $userId === '') {
                flash('error', 'Proje ve kullanıcı gerekli');
            } else {
                $targetUser = getUserById($userId);
                if (!$targetUser) {
                    flash('error', 'Kullanıcı bulunamadı');
                } elseif (!$isAdmin) {
                    // KOORDINATOR: yalnizca PROGRAMMER kullanicilari, rol MEMBER olarak ekler
                    if (getUserType($targetUser) !== 'PROGRAMMER') {
                        flash('error', 'Yalnızca programcı kullanıcıları ekleyebilirsiniz');
                    } else {
                        try {
                            $member = db_pdo_fetch(
                                "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                                array($projectId, $userId)
                            );
                            if ($member) {
                                flash('error', 'Kullanıcı zaten projede');
                            } else {
                                db_pdo_query(
                                    "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, 'MEMBER')",
                                    array($projectId, $userId)
                                );
                                // Ekledigi kisi otomatik olarak koordinatorun ekibine katilir
                                db_pdo_set_user_coordinator($currentUser['id'], $userId);
                                flash('success', 'Programcı projeye eklendi ve ekibinize atandı');
                            }
                        } catch (Exception $e) {
                            flash('error', 'Üye eklenemedi: ' . $e->getMessage());
                        }
                    }
                } else {
                    try {
                        $member = db_pdo_fetch(
                            "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                            array($projectId, $userId)
                        );
                        if ($member) {
                            db_pdo_query(
                                "UPDATE project_members SET role = ? WHERE project_id = ? AND user_id = ?",
                                array($role, $projectId, $userId)
                            );
                            flash('success', 'Üye rolü güncellendi');
                        } else {
                            db_pdo_query(
                                "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
                                array($projectId, $userId, $role)
                            );
                            flash('success', 'Üye projeye eklendi');
                        }
                    } catch (Exception $e) {
                        flash('error', 'Üye eklenemedi: ' . $e->getMessage());
                    }
                }
            }
        } elseif ($action === 'create_user') {
            // SUPER_ADMIN ve KOORDINATOR yeni kullanici olusturabilir
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            $name = trim(isset($_POST['name']) ? $_POST['name'] : '');
            $email = strtolower(trim(isset($_POST['email']) ? $_POST['email'] : ''));
            $password = isset($_POST['password']) ? $_POST['password'] : '';

            if (!pm_canManageProject($projectId, $isAdmin, $myCoordProjectIds)) {
                flash('error', 'Bu projede kullanıcı oluşturamazsınız');
            } elseif ($name === '' || $email === '' || $password === '') {
                flash('error', 'İsim, e-posta ve şifre gerekli');
            } elseif (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
                flash('error', 'Geçerli bir e-posta girin');
            } elseif (strlen($password) < 6) {
                flash('error', 'Şifre en az 6 karakter olmalı');
            } elseif (getUserByEmail($email)) {
                flash('error', 'Bu e-posta zaten kayıtlı');
            } else {
                try {
                    $role = $isAdmin && !empty($_POST['role']) ? $_POST['role'] : 'MEMBER';
                    $validRoles = array('PROJECT_MANAGER', 'COORDINATOR', 'MEMBER', 'VIEWER');
                    if (!in_array($role, $validRoles, true)) $role = 'MEMBER';
                    $userType = $isAdmin && !empty($_POST['user_type']) ? $_POST['user_type'] : 'PROGRAMMER';

                    $newId = generateId();
                    db_pdo_create_user($newId, $name, $email, passwordHash($password),
                        $isAdmin ? _pdo_global_role($role) : null, $userType);
                    db_pdo_query(
                        "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
                        array($projectId, $newId, $role)
                    );
                    if (!$isAdmin) {
                        // Koordinator olusturduysa kendi ekibine atar
                        db_pdo_set_user_coordinator($currentUser['id'], $newId);
                        flash('success', 'Programcı oluşturuldu ve ekibinize eklendi');
                    } else {
                        flash('success', 'Kullanıcı oluşturuldu ve projeye eklendi');
                    }
                } catch (Exception $e) {
                    flash('error', 'Kullanıcı oluşturulamadı: ' . $e->getMessage());
                }
            }
        } elseif ($action === 'set_role') {
            if (!$isAdmin) {
                http_response_code(403);
                exit('Bu işlem için yetkiniz yok.');
            }
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            $userId = isset($_POST['user_id']) ? $_POST['user_id'] : '';
            $role = isset($_POST['role']) ? $_POST['role'] : 'MEMBER';
            $validRoles = array('PROJECT_MANAGER', 'COORDINATOR', 'MEMBER', 'VIEWER');
            if (!in_array($role, $validRoles, true)) $role = 'MEMBER';
            if ($projectId > 0 && $userId !== '') {
                db_pdo_query(
                    "UPDATE project_members SET role = ? WHERE project_id = ? AND user_id = ?",
                    array($role, $projectId, $userId)
                );
                flash('success', 'Rol güncellendi');
            }
        } elseif ($action === 'remove_member') {
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            $userId = isset($_POST['user_id']) ? $_POST['user_id'] : '';
            if (!pm_canManageProject($projectId, $isAdmin, $myCoordProjectIds)) {
                flash('error', 'Bu projede üye yönetemezsiniz');
            } elseif (!$isAdmin && !isCoordinatorOf($currentUser['id'], $userId)) {
                // Koordinator yalnizca kendi ekibindekileri cikarabilir
                flash('error', 'Yalnızca kendi ekibinizdeki kullanıcıları çıkarabilirsiniz');
            } elseif ($projectId > 0 && $userId !== '') {
                db_pdo_query(
                    "DELETE FROM project_members WHERE project_id = ? AND user_id = ?",
                    array($projectId, $userId)
                );
                if (!$isAdmin) {
                    removeUserCoordinator($userId);
                }
                flash('success', 'Üye projeden çıkarıldı');
            }
        } elseif ($action === 'set_team') {
            // Ekip atama: SUPER_ADMIN herkesi bir koordinatora baglayabilir;
            // KOORDINATOR kendi ekibine kisi ekler/cikarir
            $projectId = isset($_POST['project_id']) ? (int)$_POST['project_id'] : 0;
            $userId = isset($_POST['user_id']) ? $_POST['user_id'] : '';
            $coordId = isset($_POST['coordinator_id']) ? $_POST['coordinator_id'] : '';

            if (!pm_canManageProject($projectId, $isAdmin, $myCoordProjectIds)) {
                flash('error', 'Bu projede ekip yönetemezsiniz');
            } elseif ($userId === '') {
                flash('error', 'Kullanıcı gerekli');
            } elseif ($isAdmin) {
                if ($coordId === '') {
                    removeUserCoordinator($userId);
                    flash('success', 'Ekip ataması kaldırıldı');
                } else {
                    // Koordinatorun ayni projede olmasini sagla
                    $coordMember = db_pdo_fetch(
                        "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                        array($projectId, $coordId)
                    );
                    if (!$coordMember) {
                        flash('error', 'Seçilen koordinatör bu projede değil');
                    } else {
                        db_pdo_set_user_coordinator($coordId, $userId);
                        flash('success', 'Ekip ataması güncellendi');
                    }
                }
            } else {
                // Koordinatör: toggle (coordinator_id bos ise kendi ekibinden cikarir)
                if ($coordId === $currentUser['id']) {
                    db_pdo_set_user_coordinator($currentUser['id'], $userId);
                    flash('success', 'Kullanıcı ekibinize eklendi');
                } elseif ($coordId === '') {
                    removeUserCoordinator($userId);
                    flash('success', 'Kullanıcı ekibinizden çıkarıldı');
                } else {
                    flash('error', 'Bu işlem için yetkiniz yok');
                }
            }
        }

        // Stay on the same project tab after an action
        if (!empty($_POST['redirect_to'])) {
            $to = $_POST['redirect_to'];
            // Yalnizca yerel yonlendirme (acik yonlendirme / header injection korumasi)
            if (strpos($to, "\n") !== false || strpos($to, "\r") !== false
                || preg_match('#^(?:[a-z]+://|//)#i', $to)) {
                $to = APP_URL . 'pages/admin/projects.php';
            } elseif (stripos($to, APP_URL . 'pages/admin/') === 0) {
                // zaten tam yol
            } elseif (strpos($to, '/') !== 0) {
                // goreli yol: pages/admin/ altindan baslat
                $to = APP_URL . 'pages/admin/' . $to;
            } else {
                $to = APP_URL . 'pages/admin/projects.php';
            }
            header('Location: ' . $to);
            exit;
        }
    }
}

// Data for rendering
$projects = $isAdmin ? db_pdo_get_all_projects() : $myCoordinatorProjects;

$selectedProjectId = isset($_GET['project_id']) ? (int)$_GET['project_id'] : 0;
if ($selectedProjectId <= 0 && !empty($projects[0])) {
    $selectedProjectId = (int)$projects[0]['id'];
}
// Koordinator yalnizca kendi projelerini secebilmeli
if (!pm_canManageProject($selectedProjectId, $isAdmin, $myCoordProjectIds)) {
    $selectedProjectId = !empty($projects[0]) ? (int)$projects[0]['id'] : 0;
}
$selectedProject = null;
foreach ($projects as $p) {
    if ((int)$p['id'] === $selectedProjectId) $selectedProject = $p;
}

$members = array();
if ($selectedProjectId > 0) {
    $rows = db_pdo_fetchAll(
        "SELECT pm.role, pm.viewer_scope, u.id, u.name, u.email, u.is_active, u.user_type,
                cm.coordinator_user_id, cu.name AS coordinator_name
         FROM project_members pm
         JOIN users u ON u.id = pm.user_id
         LEFT JOIN coordinator_manager cm ON cm.manager_user_id = u.id
         LEFT JOIN users cu ON cu.id = cm.coordinator_user_id
         WHERE pm.project_id = ?
         ORDER BY u.name",
        array($selectedProjectId)
    );
    $members = $rows;
}
$memberIds = array();
foreach ($members as $m) $memberIds[$m['id']] = true;

// Ekleme listesi: SUPER_ADMIN tum aktif kullanicilari gorur;
// KOORDINATOR yalnizca PROGRAMMER olanlari ekleyebilir
$allUsers = db_pdo_get_all_users(true);
if (!$isAdmin) {
    $filtered = array();
    foreach ($allUsers as $u) {
        if (getUserType($u) === 'PROGRAMMER') $filtered[] = $u;
    }
    $allUsers = $filtered;
}

// Bu projedeki koordinatorler (SUPER_ADMIN ekip atama dropdown)
$projectCoordinators = array();
foreach ($members as $m) {
    if ($m['role'] === 'COORDINATOR') {
        $projectCoordinators[$m['id']] = $m['name'];
    }
}

$memberCounts = array();
foreach ($projects as $p) {
    $c = db_pdo_fetch(
        "SELECT COUNT(*) AS cnt FROM project_members WHERE project_id = ?",
        array($p['id'])
    );
    $memberCounts[(int)$p['id']] = $c ? (int)$c['cnt'] : 0;
}

$roleLabels = array(
    'PROJECT_MANAGER' => 'Proje Yöneticisi',
    'COORDINATOR' => 'Koordinatör',
    'MEMBER' => 'Kullanıcı',
    'VIEWER' => 'Salt Okunur'
);

$redirect = 'projects.php?project_id=' . $selectedProjectId;

function pm_escape($s) { return htmlspecialchars($s, ENT_QUOTES, 'UTF-8'); }
?>
<?php include __DIR__ . '/../../includes/header.php'; ?>

<div class="p-6 max-w-6xl mx-auto">
    <div class="flex items-center justify-between mb-6">
        <div>
            <h1 class="text-2xl font-bold text-gray-900 dark:text-white">Proje Yönetimi</h1>
            <p class="text-sm text-gray-500 dark:text-gray-400 mt-1">Projeleri oluşturun, kullanıcıları projelere atayın ve rolleri belirleyin.</p>
        </div>
    </div>

    <div class="grid grid-cols-1 lg:grid-cols-3 gap-6">

        <!-- Projects list -->
        <div class="lg:col-span-1 bg-white dark:bg-gray-800 rounded-xl border border-gray-200 dark:border-gray-700 p-5">
            <h2 class="text-sm font-semibold text-gray-700 dark:text-gray-300 mb-3">Projeler</h2>
            <div class="space-y-2">
                <?php foreach ($projects as $p): ?>
                <a href="?project_id=<?php echo (int)$p['id']; ?>"
                   class="block p-3 rounded-lg border <?php echo ((int)$p['id'] === $selectedProjectId) ? 'border-blue-500 bg-blue-50 dark:bg-blue-900/30' : 'border-gray-200 dark:border-gray-700 hover:bg-gray-50 dark:hover:bg-gray-700'; ?>">
                    <div class="flex items-center justify-between">
                        <span class="text-sm font-medium text-gray-900 dark:text-white"><?php echo pm_escape($p['name']); ?></span>
                        <?php if (!(bool)$p['is_active']): ?>
                        <span class="text-xs px-1.5 py-0.5 rounded bg-gray-200 dark:bg-gray-700 text-gray-600 dark:text-gray-300">Pasif</span>
                        <?php endif; ?>
                    </div>
                    <div class="text-xs text-gray-500 dark:text-gray-400 mt-1">
                        <?php echo pm_escape($p['slug']); ?> · <?php echo $memberCounts[(int)$p['id']]; ?> üye
                    </div>
                </a>
                <?php endforeach; ?>
                <?php if (empty($projects)): ?>
                <p class="text-sm text-gray-500 dark:text-gray-400">Henüz proje yok.</p>
                <?php endif; ?>
            </div>

            <?php if ($isAdmin): ?>
            <form method="POST" class="mt-5 pt-4 border-t border-gray-200 dark:border-gray-700 space-y-2">
                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                <input type="hidden" name="action" value="create_project">
                <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                <label class="block text-xs font-medium text-gray-500 dark:text-gray-400">Yeni proje</label>
                <input type="text" name="name" required placeholder="Proje adı"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                <input type="text" name="slug" placeholder="slug (bos birakilirsa otomatik)"
                       class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                <button type="submit" class="w-full px-3 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg">Proje Oluştur</button>
            </form>
            <?php endif; ?>
        </div>

        <!-- Members -->
        <div class="lg:col-span-2 bg-white dark:bg-gray-800 rounded-xl border border-gray-200 dark:border-gray-700 p-5">
            <div class="flex items-center justify-between mb-4">
                <h2 class="text-sm font-semibold text-gray-700 dark:text-gray-300">
                    Üyeler
                    <?php if ($selectedProject): ?>
                    <span class="font-normal text-gray-500 dark:text-gray-400">— <?php echo pm_escape($selectedProject['name']); ?></span>
                    <?php endif; ?>
                </h2>
                <?php if ($selectedProject && $isAdmin): ?>
                <form method="POST" onsubmit="return confirm('Proje pasifleştirilsin mi?');">
                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                    <input type="hidden" name="action" value="toggle_project">
                    <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                    <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                    <button type="submit" class="text-xs px-2.5 py-1.5 rounded-lg border border-gray-300 dark:border-gray-600 text-gray-600 dark:text-gray-300 hover:bg-gray-50 dark:hover:bg-gray-700">
                        <?php echo (bool)$selectedProject['is_active'] ? 'Pasifleştir' : 'Aktifleştir'; ?>
                    </button>
                </form>
                <?php endif; ?>
            </div>

            <?php if ($selectedProject): ?>
            <div class="overflow-x-auto">
                <table class="w-full text-sm">
                    <thead>
                        <tr class="text-left text-xs text-gray-500 dark:text-gray-400 border-b border-gray-200 dark:border-gray-700">
                            <th class="pb-2 pr-3">Kullanıcı</th>
                            <th class="pb-2 pr-3">Rol</th>
                            <th class="pb-2 pr-3">Ekip</th>
                            <th class="pb-2 pr-3 w-24">Durum</th>
                            <th class="pb-2 w-24">İşlem</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($members as $m): ?>
                        <tr class="border-b border-gray-100 dark:border-gray-700/60">
                            <td class="py-2.5 pr-3">
                                <div class="font-medium text-gray-900 dark:text-white"><?php echo pm_escape($m['name']); ?></div>
                                <div class="text-xs text-gray-500 dark:text-gray-400"><?php echo pm_escape($m['email']); ?></div>
                            </td>
                            <td class="py-2.5 pr-3">
                                <?php if ($isAdmin): ?>
                                <form method="POST" class="flex items-center gap-2">
                                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                    <input type="hidden" name="action" value="set_role">
                                    <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                                    <input type="hidden" name="user_id" value="<?php echo pm_escape($m['id']); ?>">
                                    <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                                    <select name="role" onchange="this.form.submit()"
                                            class="text-xs rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-2 py-1">
                                        <?php foreach ($roleLabels as $rk => $rl): ?>
                                        <option value="<?php echo $rk; ?>" <?php echo $m['role'] === $rk ? 'selected' : ''; ?>><?php echo $rl; ?></option>
                                        <?php endforeach; ?>
                                    </select>
                                </form>
                                <?php else: ?>
                                <span class="text-xs"><?php echo isset($roleLabels[$m['role']]) ? $roleLabels[$m['role']] : pm_escape($m['role']); ?></span>
                                <?php endif; ?>
                            </td>
                            <td class="py-2.5 pr-3">
                                <?php if ($isAdmin): ?>
                                <form method="POST" class="flex items-center gap-2">
                                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                    <input type="hidden" name="action" value="set_team">
                                    <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                                    <input type="hidden" name="user_id" value="<?php echo pm_escape($m['id']); ?>">
                                    <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                                    <select name="coordinator_id" onchange="this.form.submit()"
                                            class="text-xs rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-2 py-1">
                                        <option value="">— yok —</option>
                                        <?php foreach ($projectCoordinators as $cid => $cname): ?>
                                        <?php if ($cid === $m['id']) continue; // kendi kendine baglanamaz ?>
                                        <option value="<?php echo pm_escape($cid); ?>" <?php echo (!empty($m['coordinator_user_id']) && $m['coordinator_user_id'] === $cid) ? 'selected' : ''; ?>>
                                            <?php echo pm_escape($cname); ?>
                                        </option>
                                        <?php endforeach; ?>
                                    </select>
                                </form>
                                <?php else: ?>
                                <?php $inMyTeam = !empty($m['coordinator_user_id']) && $m['coordinator_user_id'] === $currentUser['id']; ?>
                                <?php if ($inMyTeam): ?>
                                <span class="text-xs px-1.5 py-0.5 rounded bg-blue-100 text-blue-700 dark:bg-blue-900/40 dark:text-blue-300">Ekipte</span>
                                <?php elseif (getUserType($m) === 'PROGRAMMER'): ?>
                                <form method="POST" style="display:inline">
                                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                    <input type="hidden" name="action" value="set_team">
                                    <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                                    <input type="hidden" name="user_id" value="<?php echo pm_escape($m['id']); ?>">
                                    <input type="hidden" name="coordinator_id" value="<?php echo pm_escape($currentUser['id']); ?>">
                                    <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                                    <button type="submit" class="text-xs px-2 py-0.5 rounded bg-blue-600 text-white hover:bg-blue-700">Ekibe Ekle</button>
                                </form>
                                <?php else: ?>
                                <span class="text-xs text-gray-400">—</span>
                                <?php endif; ?>
                                <?php endif; ?>
                            </td>
                            <td class="py-2.5 pr-3">
                                <?php if ((bool)$m['is_active']): ?>
                                <span class="text-xs px-1.5 py-0.5 rounded bg-emerald-100 text-emerald-700 dark:bg-emerald-900/40 dark:text-emerald-300">Aktif</span>
                                <?php else: ?>
                                <span class="text-xs px-1.5 py-0.5 rounded bg-gray-200 text-gray-600 dark:bg-gray-700 dark:text-gray-300">Pasif</span>
                                <?php endif; ?>
                            </td>
                            <td class="py-2.5">
                                <?php if ($isAdmin || (!empty($m['coordinator_user_id']) && $m['coordinator_user_id'] === $currentUser['id'])): ?>
                                <form method="POST" onsubmit="return confirm('Üye projeden çıkarılsın mı?');">
                                    <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                                    <input type="hidden" name="action" value="remove_member">
                                    <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                                    <input type="hidden" name="user_id" value="<?php echo pm_escape($m['id']); ?>">
                                    <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                                    <button type="submit" class="text-xs px-2 py-1 rounded-lg text-red-600 hover:bg-red-50 dark:hover:bg-red-900/20">Çıkar</button>
                                </form>
                                <?php endif; ?>
                            </td>
                        </tr>
                        <?php endforeach; ?>
                        <?php if (empty($members)): ?>
                        <tr><td colspan="5" class="py-4 text-sm text-gray-500 dark:text-gray-400">Bu projede üye yok.</td></tr>
                        <?php endif; ?>
                    </tbody>
                </table>
            </div>

            <?php if ($isAdmin || $selectedProject): ?>
            <form method="POST" class="mt-5 pt-4 border-t border-gray-200 dark:border-gray-700 flex flex-wrap items-end gap-3">
                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                <input type="hidden" name="action" value="add_member">
                <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                <div class="flex-1 min-w-[200px]">
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">
                        <?php echo $isAdmin ? 'Kullanıcı ekle' : 'Programcı ekle (ekibinize)'; ?>
                    </label>
                    <select name="user_id" class="w-full text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                        <option value="">— kullanıcı seçin —</option>
                        <?php foreach ($allUsers as $u): ?>
                        <?php if (isset($memberIds[$u['id']])) continue; ?>
                        <option value="<?php echo pm_escape($u['id']); ?>"><?php echo pm_escape($u['name'] . ' (' . $u['email'] . ')'); ?></option>
                        <?php endforeach; ?>
                    </select>
                    <?php if (!$isAdmin): ?>
                    <p class="text-xs text-gray-400 mt-1">Yalnızca programcılar listelenir; eklenen kullanıcı otomatik ekibinize atanır.</p>
                    <?php endif; ?>
                </div>
                <?php if ($isAdmin): ?>
                <div>
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Rol</label>
                    <select name="role" class="text-sm rounded-lg border border-gray-300 dark:border-gray-600 bg-white dark:bg-gray-700 text-gray-900 dark:text-white px-3 py-2">
                        <?php foreach ($roleLabels as $rk => $rl): ?>
                        <option value="<?php echo $rk; ?>"><?php echo $rl; ?></option>
                        <?php endforeach; ?>
                    </select>
                </div>
                <?php endif; ?>
                <button type="submit" class="px-4 py-2 text-sm font-medium text-white bg-blue-600 hover:bg-blue-700 rounded-lg">Ekle</button>
            </form>

            <?php if (!$isAdmin): ?>
            <!-- Koordinator: yeni programci olustur -->
            <form method="POST" class="mt-4 pt-4 border-t border-dashed border-gray-200 dark:border-gray-700 grid grid-cols-1 md:grid-cols-4 gap-3 items-end">
                <input type="hidden" name="csrf_token" value="<?php echo $csrfToken; ?>">
                <input type="hidden" name="action" value="create_user">
                <input type="hidden" name="project_id" value="<?php echo (int)$selectedProject['id']; ?>">
                <input type="hidden" name="redirect_to" value="<?php echo $redirect; ?>">
                <div>
                    <label class="block text-xs font-medium text-gray-500 dark:text-gray-400 mb-1">Yeni programcı — İsim</label>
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
                <button type="submit" class="px-4 py-2 text-sm font-medium text-white bg-emerald-600 hover:bg-emerald-700 rounded-lg">Oluştur ve Ekle</button>
            </form>
            <?php endif; ?>
            <?php endif; ?>

            <?php else: ?>
            <p class="text-sm text-gray-500 dark:text-gray-400">Proje seçin.</p>
            <?php endif; ?>
        </div>
    </div>
</div>

<?php include __DIR__ . '/../../includes/footer.php'; ?>
