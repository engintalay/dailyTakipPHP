<?php
/**
 * Application configuration bootstrap
 * Main settings live in the project root config.php
 */

// Start output buffering to prevent whitespace issues
ob_start();

require_once __DIR__ . '/../config.php';

// Additional / legacy constants not defined in root config.php
if (!defined('APP_DESCRIPTION')) define('APP_DESCRIPTION', 'Ekip Daily Takip Sistemi');
if (!defined('ROLE_ADMIN')) define('ROLE_ADMIN', 'ADMIN'); // legacy role (maps to COORDINATOR in v2)
if (!defined('DEFAULT_PAGE_SIZE')) define('DEFAULT_PAGE_SIZE', 20);
if (!defined('MAX_PAGE_SIZE')) define('MAX_PAGE_SIZE', 100);
if (!defined('MAX_FILE_SIZE')) define('MAX_FILE_SIZE', MAX_UPLOAD_SIZE);

$GLOBALS['ALLOWED_EXTENSIONS'] = ALLOWED_EXTENSIONS;

// Session configuration - 1 day lifetime
ini_set('session.cookie_httponly', 1);
ini_set('session.use_only_cookies', 1);
ini_set('session.cookie_secure', isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on' ? 1 : 0);
ini_set('session.cookie_lifetime', 86400);
ini_set('session.gc_maxlifetime', 86400);

// Initialize database backend (PostgreSQL via PDO or legacy JSON)
require_once __DIR__ . '/db.php';
initDatabase();

// Include auth
require_once __DIR__ . '/auth.php';
require_once __DIR__ . '/functions.php';
require_once __DIR__ . '/activity_log.php';

// Otomatik islem logu (login dahil tum sayfa/API istekleri)
if (PHP_SAPI !== 'cli') {
    activity_log_auto();
}
