<?php
/**
 * dailyTakip - PHP 5.3 Compatible Daily Tracking System
 * Configuration file
 */

// Error reporting for PHP 5.3
error_reporting(E_ALL & ~E_DEPRECATED & ~E_STRICT);
ini_set('display_errors', '1');
ini_set('date.timezone', 'Europe/Istanbul');

// Application settings
define('APP_NAME', 'dailyTakip');
define('APP_TITLE', 'Ekip Daily Takip Sistemi');
define('APP_VERSION', '2.0.0');
define('APP_URL', 'http://' . (isset($_SERVER['HTTP_HOST']) ? $_SERVER['HTTP_HOST'] : 'localhost') . '/dailyTakip/');

// Database configuration - PostgreSQL
define('DB_TYPE', 'pgsql'); // 'pgsql' veya 'mysql'
define('DB_HOST', '127.0.0.1');
define('DB_PORT', 5432);
define('DB_NAME', 'dailytakip');
define('DB_USER', 'dailytakip_user');
define('DB_PASS', '2nYrLFSwkzS6KY3A');

// Session configuration
define('SESSION_NAME', 'dailytakip_session');
define('SESSION_LIFETIME', 86400 * 30); // 30 days

// Password hashing cost (PHP 5.3 compatible)
define('PASSWORD_COST', 12);

// Roles (v2 - Hiyerarşik rol yapısı)
define('ROLE_SUPER_ADMIN', 'SUPER_ADMIN');
define('ROLE_PROJECT_MANAGER', 'PROJECT_MANAGER');
define('ROLE_COORDINATOR', 'COORDINATOR');
define('ROLE_MEMBER', 'MEMBER');
define('ROLE_VIEWER', 'VIEWER');

// Viewer scope
define('VIEWER_SCOPE_MANAGER', 'MANAGER');
define('VIEWER_SCOPE_USER', 'USER');

// Status types
define('STATUS_OFFICE', 'OFFICE');
define('STATUS_REMOTE', 'REMOTE');
define('STATUS_LEAVE', 'LEAVE');
define('STATUS_SICK', 'SICK');

// Pagination
define('ITEMS_PER_PAGE', 50);

// Upload settings
define('UPLOAD_DIR', __DIR__ . '/uploads');
define('MAX_UPLOAD_SIZE', 10 * 1024 * 1024); // 10MB
define('ALLOWED_EXTENSIONS', array('pdf', 'doc', 'docx', 'xls', 'xlsx', 'png', 'jpg', 'jpeg', 'gif', 'txt', 'zip', 'rar'));

// Sybase (EVDO) - tatil senkronizasyonu
if (!defined('SYBASE_HOST')) define('SYBASE_HOST', '10.251.65.134');
if (!defined('SYBASE_PORT')) define('SYBASE_PORT', '4300');
if (!defined('SYBASE_USER')) define('SYBASE_USER', 'sa');
if (!defined('SYBASE_PASS')) define('SYBASE_PASS', 'Oracle123t');
if (!defined('SYBASE_DB')) define('SYBASE_DB', 'EVDO');

// Create directories if not exist
if (defined('DB_PATH') && !is_dir(dirname(DB_PATH))) {
    mkdir(dirname(DB_PATH), 0755, true);
}
if (!is_dir(UPLOAD_DIR)) {
    mkdir(UPLOAD_DIR, 0755, true);
}
