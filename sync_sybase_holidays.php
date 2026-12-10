<?php
/**
 * Sybase ASE -> PostgreSQL tatil senkronizasyonu
 *
 * Kaynak tablolar (EVDO veritabani):
 *   EVDO..PTATILGUNLERI          (ILKTATILGUNU, SONTATILGUNU, ACIKLAMAKODU)
 *   EVDO..PYARIM_CALISMA_GUNLERI (TARIH, ACIKLAMAKODU)
 *
 * Kullanim:
 *   SYBASE_PASS='***' php sync_sybase_holidays.php --dry-run
 *   SYBASE_PASS='***' php sync_sybase_holidays.php
 *   SYBASE_PASS='***' php sync_sybase_holidays.php --from=2026-01-01 --project=1
 *
 * Ortam degiskenleri:
 *   SYBASE_HOST (varsayilan 10.251.65.134)
 *   SYBASE_PORT (varsayilan 4300)
 *   SYBASE_USER (varsayilan sa)
 *   SYBASE_PASS (zorunlu)
 *   SYBASE_DB   (varsayilan EVDO)
 *
 * Not: Bu script pdo_dblib (FreeTDS) gerektirir. Sunucuda kurulu olmalidir.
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

function out($msg) { echo $msg . "\n"; }

$dryRun = in_array('--dry-run', $argv, true);
$fromArg = cli_arg_value($argv, 'from');
$projectArg = cli_arg_value($argv, 'project');

$fromDate = $fromArg ? $fromArg : date('Y-01-01');
if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $fromDate)) {
    exit("HATA: --from formati YYYY-MM-DD olmali\n");
}

$sybaseHost = getenv('SYBASE_HOST') ?: '10.251.65.134';
$sybasePort = getenv('SYBASE_PORT') ?: '4300';
$sybaseUser = getenv('SYBASE_USER') ?: 'sa';
$sybasePass = getenv('SYBASE_PASS');
$sybaseDb   = getenv('SYBASE_DB') ?: 'EVDO';

if (!$sybasePass) {
    exit("HATA: SYBASE_PASS ortam degiskeni gerekli\n");
}

if (!in_array('dblib', PDO::getAvailableDrivers(), true)) {
    exit("HATA: pdo_dblib surucusu yok. Sunucuda php-dblib / php-sybase kurulmali.\n");
}

out('Sybase: ' . $sybaseUser . '@' . $sybaseHost . ':' . $sybasePort . '/' . $sybaseDb);
out('Baslangic tarihi: ' . $fromDate . ($dryRun ? ' (DRY-RUN)' : ''));

// ---------------------------------------------------------------
// 1) Sybase baglantisi
// ---------------------------------------------------------------
try {
    $sybase = new PDO(
        'dblib:host=' . $sybaseHost . ':' . $sybasePort . ';dbname=' . $sybaseDb . ';charset=UTF-8',
        $sybaseUser,
        $sybasePass,
        array(PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION)
    );
} catch (PDOException $e) {
    exit('HATA: Sybase baglantisi kurulamadi: ' . $e->getMessage() . "\n");
}
out('Sybase baglantisi OK');

// ---------------------------------------------------------------
// 2) PostgreSQL / uygulama bootstrap
// ---------------------------------------------------------------
require_once __DIR__ . '/config.php';

if ($projectArg !== null && $projectArg !== '') {
    $_SESSION['project_id'] = (int)$projectArg;
}
$projectId = function_exists('db_pdo_get_project_id') ? db_pdo_get_project_id() : 1;
out('Hedef proje_id: ' . $projectId);

// ---------------------------------------------------------------
// 3) Kaynak verileri cek
// ---------------------------------------------------------------
$fromCompact = str_replace('-', '', $fromDate);

try {
    $stmt = $sybase->prepare(
        "SELECT ILKTATILGUNU, SONTATILGUNU, ACIKLAMAKODU
         FROM EVDO..PTATILGUNLERI
         WHERE SONTATILGUNU >= ?"
    );
    $stmt->execute(array($fromCompact));
    $fullRows = $stmt->fetchAll(PDO::FETCH_ASSOC);

    $stmt = $sybase->prepare(
        "SELECT TARIH, ACIKLAMAKODU
         FROM EVDO..PYARIM_CALISMA_GUNLERI
         WHERE TARIH >= ?"
    );
    $stmt->execute(array($fromCompact));
    $halfRows = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (PDOException $e) {
    exit('HATA: Sybase sorgusu basarisiz: ' . $e->getMessage() . "\n");
}

out('PTATILGUNLERI: ' . count($fullRows) . ' kayit');
out('PYARIM_CALISMA_GUNLERI: ' . count($halfRows) . ' kayit');

// ---------------------------------------------------------------
// 4) Tarihleri normalize et
// ---------------------------------------------------------------
function sybase_date($value) {
    $digits = preg_replace('/\D/', '', (string)$value);
    if (strlen($digits) !== 8) return null;
    $y = substr($digits, 0, 4);
    $m = substr($digits, 4, 2);
    $d = substr($digits, 6, 2);
    if (!checkdate((int)$m, (int)$d, (int)$y)) return null;
    return $y . '-' . $m . '-' . $d;
}

$fullDays = array(); // date => name
foreach ($fullRows as $row) {
    $start = sybase_date($row['ILKTATILGUNU']);
    $end = sybase_date($row['SONTATILGUNU']);
    $name = trim((string)$row['ACIKLAMAKODU']);
    if (!$start || !$end || $name === '') continue;
    if ($end < $start) { $tmp = $start; $start = $end; $end = $tmp; }

    $cursor = new DateTime($start);
    $last = new DateTime($end);
    $guard = 0;
    while ($cursor <= $last && $guard < 400) {
        $fullDays[$cursor->format('Y-m-d')] = $name;
        $cursor->modify('+1 day');
        $guard++;
    }
}

$halfDays = array(); // date => name
foreach ($halfRows as $row) {
    $date = sybase_date($row['TARIH']);
    $name = trim((string)$row['ACIKLAMAKODU']);
    if (!$date || $name === '') continue;
    $halfDays[$date] = $name;
}

// Tam gun, yarim gunden onceliklidir
foreach (array_keys($fullDays) as $date) {
    unset($halfDays[$date]);
}

out('Islenecek tam gun: ' . count($fullDays) . ', yarim gun: ' . count($halfDays));

// ---------------------------------------------------------------
// 5) PostgreSQL'e yaz
// ---------------------------------------------------------------
function holiday_upsert($projectId, $date, $name, $isHalfDay, $dryRun) {
    $existing = db_pdo_fetch(
        "SELECT id, name, is_half_day FROM holidays WHERE date = ? AND project_id = ?",
        array($date, $projectId)
    );
    $isHalfDayInt = $isHalfDay ? 1 : 0;

    if ($existing) {
        $existingHalf = in_array($existing['is_half_day'], array(true, 1, '1', 't', 'true'), true);
        if ($existing['name'] === $name && $existingHalf === $isHalfDay) {
            return 'skip';
        }
        if (!$dryRun) {
            db_pdo_query(
                "UPDATE holidays SET name = ?, is_half_day = ? WHERE id = ?",
                array($name, $isHalfDayInt, $existing['id'])
            );
        }
        return 'update';
    }

    if (!$dryRun) {
        db_pdo_query(
            "INSERT INTO holidays (project_id, date, name, is_global, is_half_day)
             VALUES (?, ?, ?, 0, ?)",
            array($projectId, $date, $name, $isHalfDayInt)
        );
    }
    return 'insert';
}

$stats = array('insert' => 0, 'update' => 0, 'skip' => 0, 'error' => 0);

foreach ($fullDays as $date => $name) {
    try {
        $r = holiday_upsert($projectId, $date, $name, false, $dryRun);
        $stats[$r]++;
        if ($r !== 'skip') out('  ' . strtoupper($r) . ' ' . $date . ' ' . $name);
    } catch (Exception $e) {
        $stats['error']++;
        out('  ERROR ' . $date . ': ' . $e->getMessage());
    }
}

foreach ($halfDays as $date => $name) {
    try {
        $r = holiday_upsert($projectId, $date, $name, true, $dryRun);
        $stats[$r]++;
        if ($r !== 'skip') out('  ' . strtoupper($r) . ' ' . $date . ' ' . $name . ' (yarim gun)');
    } catch (Exception $e) {
        $stats['error']++;
        out('  ERROR ' . $date . ': ' . $e->getMessage());
    }
}

out('');
out('Ozet: insert=' . $stats['insert'] . ' update=' . $stats['update']
    . ' skip=' . $stats['skip'] . ' error=' . $stats['error']);
if ($dryRun) {
    out('DRY-RUN: hicbir degisiklik yazilmadi.');
}
