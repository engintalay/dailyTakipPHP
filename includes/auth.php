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

function login($email, $password) {
    $user = getUserByEmail(trim($email));

    if (!$user || !$user['is_active'] || !verifyPassword($password, $user['password_hash'])) {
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
