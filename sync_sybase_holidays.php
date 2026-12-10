<?php
/**
 * Sybase ASE -> PostgreSQL tatil senkronizasyonu (CLI)
 *
 * Kullanim:
 *   SYBASE_PASS='***' php sync_sybase_holidays.php --dry-run
 *   SYBASE_PASS='***' php sync_sybase_holidays.php
 *   SYBASE_PASS='***' php sync_sybase_holidays.php --from=2026-01-01 --project=1
 */

if (php_sapi_name() !== 'cli') {
    exit("Bu script yalnizca komut satirindan calistirilabilir.\n");
}

function cli_arg_value($argv, $name) {
    $prefix = '--' . $name . '=';
    foreach ($argv as $arg) {
        if (strpos($arg, $prefix) === 0) {
            return substr($arg, strlen($prefix));
        }
    }
    return null;
}

$dryRun = in_array('--dry-run', $argv, true);
$fromArg = cli_arg_value($argv, 'from');
$projectArg = cli_arg_value($argv, 'project');

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/sybase_holidays.php';

if ($projectArg !== null && $projectArg !== '') {
    $_SESSION['project_id'] = (int)$projectArg;
}

$result = sync_holidays_from_sybase($fromArg, isset($_SESSION['project_id']) ? (int)$_SESSION['project_id'] : null, $dryRun);

foreach ((isset($result['lines']) ? $result['lines'] : array()) as $line) {
    echo $line . "\n";
}

if (empty($result['ok'])) {
    echo 'HATA: ' . (isset($result['error']) ? $result['error'] : 'bilinmeyen hata') . "\n";
    exit(1);
}
