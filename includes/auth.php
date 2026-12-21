<?php
/**
 * Authentication system for dailyTakip
 * PHP 5.3 compatible - JSON file-based storage
 */
require_once __DIR__ . '/config.php';
require_once __DIR__ . '/db.php';
require_once __DIR__ . '/functions.php';

session_start();

// Session timeout check - 1 day (86400 seconds)
if (isset($_SESSION['login_time']) && (time() - $_SESSION['login_time']) > 86400) {
    // Session expired, destroy and redirect
    session_destroy();
    session_start();
    session_regenerate_id(true);
    if (isset($_SERVER['HTTP_X_REQUESTED_WITH']) && $_SERVER['HTTP_X_REQUESTED_WITH'] === 'XMLHttpRequest') {
        jsonResponse(array('error' => 'Session expired'), 401);
    }
    header('Location: ' . APP_URL . 'login.php?expired=1');
    exit;
}

function getClientIp() {
    $candidates = array('HTTP_X_FORWARDED_FOR', 'HTTP_X_REAL_IP', 'REMOTE_ADDR');
    foreach ($candidates as $key) {
        if (empty($_SERVER[$key])) continue;
        $value = trim($_SERVER[$key]);
        if ($key === 'HTTP_X_FORWARDED_FOR' && strpos($value, ',') !== false) {
            $parts = explode(',', $value);
            $value = trim($parts[0]);
        }
        $value = preg_replace('/[^0-9a-fA-F:\\.]/', '', $value);
        if ($value !== '') {
            if (function_exists('mb_substr')) return mb_substr($value, 0, 64, 'UTF-8');
            return substr($value, 0, 64);
        }
    }
    return '';
}

function recordLoginLog($user, $success = true) {
    if (!function_exists('db_pdo_insert_login_log')) return false;
    $ua = isset($_SERVER['HTTP_USER_AGENT']) ? (string)$_SERVER['HTTP_USER_AGENT'] : '';
    if (function_exists('mb_substr')) $ua = mb_substr($ua, 0, 1000, 'UTF-8');
    else $ua = substr($ua, 0, 1000);

    $email = '';
    $name = '';
    $userId = null;
    if (is_array($user)) {
        $email = isset($user['email']) ? (string)$user['email'] : '';
        $name = isset($user['name']) ? (string)$user['name'] : '';
        $userId = isset($user['id']) ? $user['id'] : null;
    }

    try {
        db_pdo_insert_login_log(array(
            'user_id' => $userId,
            'user_name' => $name,
            'email' => $email,
            'ip_address' => getClientIp(),
            'user_agent' => $ua,
            'success' => $success ? true : false,
        ));
        return true;
    } catch (Exception $e) {
        error_log('login log: ' . $e->getMessage());
        return false;
    }
}

function login($email, $password) {
    $emailNorm = strtolower(trim($email));
    $user = getUserByEmail($emailNorm);

    if (!$user || !$user['is_active'] || !verifyPassword($password, $user['password_hash'])) {
        // Hatali deneme de kaydedilsin (kullanici bulunduysa bilgileriyle, yoksa e-posta ile)
        $logUser = is_array($user) ? $user : array('id' => null, 'name' => '', 'email' => $emailNorm);
        recordLoginLog($logUser, false);
        return false;
    }

    // Set session
    $_SESSION['user_id'] = $user['id'];
    $_SESSION['user_name'] = $user['name'];
    $_SESSION['user_email'] = $user['email'];
    $_SESSION['role'] = $user['role'];
    $_SESSION['login_time'] = time();

    // Select active project (PostgreSQL backend)
    if (function_exists('db_pdo_fetch')) {
        try {
            $membership = db_pdo_fetch(
                "SELECT project_id FROM project_members WHERE user_id = ? ORDER BY id LIMIT 1",
                array($user['id'])
            );
            if ($membership) {
                $_SESSION['project_id'] = (int)$membership['project_id'];
            } elseif (!isset($_SESSION['project_id'])) {
                $project = db_pdo_fetch("SELECT id FROM projects WHERE is_active = true ORDER BY id LIMIT 1");
                if ($project) $_SESSION['project_id'] = (int)$project['id'];
            }
        } catch (Exception $e) {
            error_log('login project selection: ' . $e->getMessage());
        }
    }

    // Basarili login kaydi (hata girisi engellemez)
    recordLoginLog($user, true);

    // Create attendance record for today (proje seciminden sonra; hata girisi engellemez)
    try {
        createAttendanceForToday($user['id']);
    } catch (Exception $e) {
        error_log('login attendance: ' . $e->getMessage());
    }

    session_regenerate_id(true);

    return array(
        'id' => $user['id'],
        'name' => $user['name'],
        'email' => $user['email'],
        'role' => $user['role']
    );
}

function logout() {
    $user = function_exists('getCurrentUser') ? getCurrentUser() : null;
    if ($user) {
        logActivity('auth.logout', 'user', isset($user['id']) ? $user['id'] : '', array('email' => isset($user['email']) ? $user['email'] : ''));
    } else {
        logActivity('auth.logout', 'user', '', array());
    }
    session_destroy();
    session_start();
    session_regenerate_id(true);
}

function createAttendanceForToday($userId) {
    $today = date('Y-m-d');
    $attendance = getAttendanceByUserAndDate($userId, $today);

    if (!$attendance) {
        setAttendance($userId, $today, true);
    }
}

function isLoggedIn() {
    return isset($_SESSION['user_id']);
}

function getCurrentUser() {
    if (!isLoggedIn()) return null;

    return getUserById($_SESSION['user_id']);
}

function getEffectiveUser() {
    if (!isLoggedIn()) return null;

    $userId = isset($_SESSION['impersonating_user_id']) ? $_SESSION['impersonating_user_id'] : $_SESSION['user_id'];

    return getUserById($userId);
}

function isAdmin($user = null) {
    if (!$user) $user = getCurrentUser();
    if (!$user || !isset($user['role'])) return false;
    // Legacy ADMIN plus v2 management roles
    return in_array($user['role'], array('ADMIN', 'COORDINATOR', 'PROJECT_MANAGER', 'SUPER_ADMIN'), true);
}

function canViewManagement($user = null) {
    if (!$user) $user = getCurrentUser();
    if (!$user || !isset($user['role'])) return false;
    return isAdmin($user) || $user['role'] === ROLE_VIEWER;
}

function requireManagementAccess() {
    $user = requireLogin();
    if (!canViewManagement($user)) {
        if (isset($_SERVER['HTTP_X_REQUESTED_WITH']) && $_SERVER['HTTP_X_REQUESTED_WITH'] === 'XMLHttpRequest') {
            jsonResponse(array('error' => 'Management access required'), 403);
        }
        header('Location: ' . APP_URL . 'index.php');
        exit;
    }
    return $user;
}

function requireLogin() {
    if (!isLoggedIn()) {
        if (isset($_SERVER['HTTP_X_REQUESTED_WITH']) && $_SERVER['HTTP_X_REQUESTED_WITH'] === 'XMLHttpRequest') {
            jsonResponse(array('error' => 'Unauthorized'), 401);
        }
        header('Location: ' . APP_URL . 'login.php');
        exit;
    }
    return getEffectiveUser();
}

function isSuperAdmin($user = null) {
    if (!$user) $user = getCurrentUser();
    if (!$user || !isset($user['role'])) return false;
    return $user['role'] === 'SUPER_ADMIN';
}

function requireSuperAdmin() {
    $user = requireLogin();
    if (!isSuperAdmin($user)) {
        if (isset($_SERVER['HTTP_X_REQUESTED_WITH']) && $_SERVER['HTTP_X_REQUESTED_WITH'] === 'XMLHttpRequest') {
            jsonResponse(array('error' => 'Super admin required'), 403);
        }
        header('Location: ' . APP_URL . 'index.php');
        exit;
    }
    return $user;
}

function requireAdminAccess() {
    $user = requireLogin();
    if (!isAdmin($user)) {
        if (isset($_SERVER['HTTP_X_REQUESTED_WITH']) && $_SERVER['HTTP_X_REQUESTED_WITH'] === 'XMLHttpRequest') {
            jsonResponse(array('error' => 'Admin required'), 403);
        }
        header('Location: ' . APP_URL . 'index.php');
        exit;
    }
    return $user;
}

function impersonate($targetUserId) {
    $currentUser = getCurrentUser();
    if (!$currentUser || !isAdmin($currentUser)) {
        return false;
    }

    // Verify target user exists and is active
    $targetUser = getUserById($targetUserId);
    if (!$targetUser || !$targetUser['is_active']) {
        return false;
    }

    $_SESSION['impersonating_user_id'] = $targetUserId;
    return true;
}

function stopImpersonation() {
    if (isset($_SESSION['impersonating_user_id'])) {
        unset($_SESSION['impersonating_user_id']);
        return true;
    }
    return false;
}

function isImpersonating() {
    return isset($_SESSION['impersonating_user_id']);
}

function getImpersonatedUser() {
    if (!isImpersonating()) return null;

    return getUserById($_SESSION['impersonating_user_id']);
}

function getEffectiveUserId() {
    if (!isLoggedIn()) return null;

    if (isset($_SESSION['impersonating_user_id'])) {
        return $_SESSION['impersonating_user_id'];
    }
    return $_SESSION['user_id'];
}

/* ------------------- Super Admin'e gecici yukseltme ------------------- */

/**
 * Koordinator / Proje Yoneticisi super admin sifresiyle oturumunu
 * SUPER_ADMIN moduna yukseltebilir.
 */
function canElevateToSuperAdmin($user = null) {
    if (!$user) $user = getCurrentUser();
    if (!$user || !isset($user['role'])) return false;
    if (isImpersonating()) return false;
    if ($user['role'] === 'SUPER_ADMIN') return false;
    return in_array($user['role'], array('COORDINATOR', 'PROJECT_MANAGER'), true);
}

function isElevatedSuperAdmin() {
    return isset($_SESSION['elevated_from_user_id']);
}

/**
 * Super admin e-posta + sifre ile oturumu SUPER_ADMIN'e yukseltir.
 * Basarida array('success' => true), hatada array('error' => '...') doner.
 */
function elevateToSuperAdmin($superAdminEmail, $superAdminPassword) {
    $currentUser = getCurrentUser();
    if (!canElevateToSuperAdmin($currentUser)) {
        return array('error' => 'Bu islem icin yetkiniz yok');
    }

    // Brute-force siniri: 10 dakika icinde en fazla 5 hatali deneme
    $now = time();
    $attempts = isset($_SESSION['elevate_attempts']) && is_array($_SESSION['elevate_attempts'])
        ? $_SESSION['elevate_attempts'] : array();
    $attempts = array_values(array_filter($attempts, function ($t) use ($now) {
        return ($now - (int)$t) < 600;
    }));
    if (count($attempts) >= 5) {
        $_SESSION['elevate_attempts'] = $attempts;
        return array('error' => 'Cok fazla hatali deneme. Lutfen 10 dakika sonra tekrar deneyin.');
    }

    $email = trim((string)$superAdminEmail);
    $target = $email !== '' ? getUserByEmail($email) : null;

    $valid = $target
        && !empty($target['is_active'])
        && isset($target['role']) && $target['role'] === 'SUPER_ADMIN'
        && isset($target['password_hash'])
        && verifyPassword((string)$superAdminPassword, $target['password_hash']);

    if (!$valid) {
        $attempts[] = $now;
        $_SESSION['elevate_attempts'] = $attempts;
        error_log('superadmin elevation failed: from=' . $currentUser['id'] . ' target=' . $email);
        return array('error' => 'E-posta veya sifre hatali');
    }

    // Mevcut kimligi sakla (geri donus icin)
    $_SESSION['elevated_from_user_id'] = $currentUser['id'];
    $_SESSION['elevated_from_name'] = $currentUser['name'];
    $_SESSION['elevated_from_email'] = $currentUser['email'];
    $_SESSION['elevated_from_role'] = $currentUser['role'];
    $_SESSION['elevated_from_project_id'] = isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : null;
    $_SESSION['elevated_at'] = $now;
    $_SESSION['elevated_to_user_id'] = $target['id'];
    $_SESSION['elevated_to_email'] = $target['email'];

    // Oturumu super admin olarak ayarla
    $_SESSION['user_id'] = $target['id'];
    $_SESSION['user_name'] = $target['name'];
    $_SESSION['user_email'] = $target['email'];
    $_SESSION['role'] = $target['role'];
    $_SESSION['login_time'] = $now;
    unset($_SESSION['elevate_attempts']);

    // Super admin icin ilk aktif projeyi sec
    if (function_exists('db_pdo_fetch')) {
        try {
            $project = db_pdo_fetch("SELECT id FROM projects WHERE is_active = true ORDER BY id LIMIT 1");
            if ($project) $_SESSION['project_id'] = (int)$project['id'];
        } catch (Exception $e) {
            error_log('superadmin elevation project: ' . $e->getMessage());
        }
    }

    session_regenerate_id(true);
    error_log('superadmin elevation success: from=' . $currentUser['id'] . ' to=' . $target['id']);

    return array('success' => true);
}

/**
 * Yukseltilmis super admin oturumunu, yukseltmeyi yapan koordinator/PM
 * hesabina geri dondurur.
 */
function stopSuperAdminElevation() {
    if (!isElevatedSuperAdmin()) return false;

    $fromId = $_SESSION['elevated_from_user_id'];
    $fromName = isset($_SESSION['elevated_from_name']) ? $_SESSION['elevated_from_name'] : '';
    $fromEmail = isset($_SESSION['elevated_from_email']) ? $_SESSION['elevated_from_email'] : '';
    $fromRole = isset($_SESSION['elevated_from_role']) ? $_SESSION['elevated_from_role'] : 'COORDINATOR';
    $fromProject = isset($_SESSION['elevated_from_project_id']) ? $_SESSION['elevated_from_project_id'] : null;

    unset(
        $_SESSION['elevated_from_user_id'],
        $_SESSION['elevated_from_name'],
        $_SESSION['elevated_from_email'],
        $_SESSION['elevated_from_role'],
        $_SESSION['elevated_from_project_id'],
        $_SESSION['elevated_at'],
        $_SESSION['elevated_to_user_id'],
        $_SESSION['elevated_to_email'],
        // Yukseltilmis oturumda baslatilan impersonation varsa temizle
        $_SESSION['impersonating_user_id']
    );

    $_SESSION['user_id'] = $fromId;
    $_SESSION['user_name'] = $fromName;
    $_SESSION['user_email'] = $fromEmail;
    $_SESSION['role'] = $fromRole;
    $_SESSION['login_time'] = time();
    if ($fromProject) {
        $_SESSION['project_id'] = (int)$fromProject;
    }

    session_regenerate_id(true);
    error_log('superadmin elevation stopped: back to=' . $fromId);

    return true;
}
