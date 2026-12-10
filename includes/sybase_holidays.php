<?php
/**
 * Sybase ASE -> PostgreSQL tatil senkronizasyonu (ortak mantik)
 *
 * Kaynak: EVDO..PTATILGUNLERI, EVDO..PYARIM_CALISMA_GUNLERI
 * Hedef:  PostgreSQL holidays tablosu
 */

function sybase_holiday_config() {
    $cfg = array(
        'host' => defined('SYBASE_HOST') ? SYBASE_HOST : '10.251.65.134',
        'port' => defined('SYBASE_PORT') ? SYBASE_PORT : '4300',
        'user' => defined('SYBASE_USER') ? SYBASE_USER : 'sa',
        'pass' => defined('SYBASE_PASS') ? SYBASE_PASS : '',
        'db'   => defined('SYBASE_DB') ? SYBASE_DB : 'EVDO',
    );

    // Ortam degiskenleri config uzerine yazar (sifreyi kodda tutmamak icin)
    $envMap = array('host' => 'SYBASE_HOST', 'port' => 'SYBASE_PORT', 'user' => 'SYBASE_USER', 'pass' => 'SYBASE_PASS', 'db' => 'SYBASE_DB');
    foreach ($envMap as $k => $env) {
        $v = getenv($env);
        if ($v !== false && $v !== '') {
            $cfg[$k] = $v;
        }
    }
    return $cfg;
}

function sybase_date_normalize($value) {
    $digits = preg_replace('/\D/', '', (string)$value);
    if (strlen($digits) !== 8) return null;
    $y = substr($digits, 0, 4);
    $m = substr($digits, 4, 2);
    $d = substr($digits, 6, 2);
    if (!checkdate((int)$m, (int)$d, (int)$y)) return null;
    return $y . '-' . $m . '-' . $d;
}

function sybase_text_to_utf8($value) {
    $s = trim((string)$value);
    if ($s === '') return $s;
    if (function_exists('mb_check_encoding') && mb_check_encoding($s, 'UTF-8')) {
        return $s;
    }
    if (function_exists('iconv')) {
        $out = @iconv('Windows-1254', 'UTF-8//IGNORE', $s);
        if ($out !== false && $out !== '') return $out;
    }
    if (function_exists('mb_convert_encoding')) {
        return mb_convert_encoding($s, 'UTF-8', 'Windows-1254');
    }
    // Son care: gecersiz byte'lari temizle
    if (function_exists('iconv')) {
        $out = @iconv('UTF-8', 'UTF-8//IGNORE', $s);
        if ($out !== false) return $out;
    }
    return $s;
}

function sybase_holiday_upsert($projectId, $date, $name, $isHalfDay, $dryRun) {
    $existing = db_pdo_fetch(
        "SELECT id, name, is_half_day FROM holidays WHERE date = ? AND project_id = ?",
        array($date, $projectId)
    );
    $isHalfDayInt = $isHalfDay ? 1 : 0;
    $isGlobal = 0; // boolean kolonlar icin 0/1 gonderiyoruz

    if ($existing) {
        $existingHalf = in_array($existing['is_half_day'], array(true, 1, '1', 't', 'true'), true);
        if ($existing['name'] === $name && $existingHalf === $isHalfDay) {
            return 'skip';
        }
        if (!$dryRun) {
            db_pdo_query(
                "UPDATE holidays SET name = ?, is_half_day = CAST(? AS boolean) WHERE id = ?",
                array($name, $isHalfDayInt, $existing['id'])
            );
        }
        return 'update';
    }

    if (!$dryRun) {
        db_pdo_query(
            "INSERT INTO holidays (project_id, date, name, is_global, is_half_day)
             VALUES (?, ?, ?, CAST(? AS boolean), CAST(? AS boolean))",
            array($projectId, $date, $name, $isGlobal, $isHalfDayInt)
        );
    }
    return 'insert';
}

/**
 * @return array{ok:bool,error?:string,stats?:array,lines?:array,from?:string,project_id?:int,dry_run?:bool}
 */
function sync_holidays_from_sybase($fromDate = null, $projectId = null, $dryRun = false) {
    $lines = array();
    $stats = array('insert' => 0, 'update' => 0, 'skip' => 0, 'error' => 0);

    if ($fromDate === null || $fromDate === '') {
        $fromDate = date('Y-01-01');
    }
    if (!preg_match('/^\d{4}-\d{2}-\d{2}$/', $fromDate)) {
        return array('ok' => false, 'error' => 'from formati YYYY-MM-DD olmali');
    }

    $cfg = sybase_holiday_config();
    if ($cfg['pass'] === '') {
        return array('ok' => false, 'error' => 'Sybase sifresi tanimli degil (SYBASE_PASS env veya config)');
    }
    if (!in_array('dblib', PDO::getAvailableDrivers(), true)) {
        return array('ok' => false, 'error' => 'pdo_dblib surucusu yok. Sunucuda php-dblib / php-sybase kurulmali.');
    }

    if ($projectId === null) {
        $projectId = function_exists('db_pdo_get_project_id') ? db_pdo_get_project_id() : 1;
    }
    $projectId = (int)$projectId;

    $lines[] = 'Sybase: ' . $cfg['user'] . '@' . $cfg['host'] . ':' . $cfg['port'] . '/' . $cfg['db'];
    $lines[] = 'Baslangic tarihi: ' . $fromDate . ($dryRun ? ' (DRY-RUN)' : '');
    $lines[] = 'Hedef proje_id: ' . $projectId;

    try {
        $sybase = new PDO(
            'dblib:host=' . $cfg['host'] . ':' . $cfg['port'] . ';dbname=' . $cfg['db'] . ';charset=UTF-8',
            $cfg['user'],
            $cfg['pass'],
            array(PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION)
        );
    } catch (PDOException $e) {
        return array('ok' => false, 'error' => 'Sybase baglantisi kurulamadi: ' . $e->getMessage(), 'lines' => $lines);
    }
    $lines[] = 'Sybase baglantisi OK';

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
        return array('ok' => false, 'error' => 'Sybase sorgusu basarisiz: ' . $e->getMessage(), 'lines' => $lines);
    }

    $lines[] = 'PTATILGUNLERI: ' . count($fullRows) . ' kayit';
    $lines[] = 'PYARIM_CALISMA_GUNLERI: ' . count($halfRows) . ' kayit';

    $fullDays = array();
    foreach ($fullRows as $row) {
        $start = sybase_date_normalize($row['ILKTATILGUNU']);
        $end = sybase_date_normalize($row['SONTATILGUNU']);
        $name = sybase_text_to_utf8($row['ACIKLAMAKODU']);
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

    $halfDays = array();
    foreach ($halfRows as $row) {
        $date = sybase_date_normalize($row['TARIH']);
        $name = sybase_text_to_utf8($row['ACIKLAMAKODU']);
        if (!$date || $name === '') continue;
        $halfDays[$date] = $name;
    }
    foreach (array_keys($fullDays) as $date) {
        unset($halfDays[$date]);
    }

    $lines[] = 'Islenecek tam gun: ' . count($fullDays) . ', yarim gun: ' . count($halfDays);

    foreach ($fullDays as $date => $name) {
        try {
            $r = sybase_holiday_upsert($projectId, $date, $name, false, $dryRun);
            $stats[$r]++;
            if ($r !== 'skip') $lines[] = strtoupper($r) . ' ' . $date . ' ' . $name;
        } catch (Exception $e) {
            $stats['error']++;
            $lines[] = 'ERROR ' . $date . ': ' . $e->getMessage();
        }
    }
    foreach ($halfDays as $date => $name) {
        try {
            $r = sybase_holiday_upsert($projectId, $date, $name, true, $dryRun);
            $stats[$r]++;
            if ($r !== 'skip') $lines[] = strtoupper($r) . ' ' . $date . ' ' . $name . ' (yarim gun)';
        } catch (Exception $e) {
            $stats['error']++;
            $lines[] = 'ERROR ' . $date . ': ' . $e->getMessage();
        }
    }

    $lines[] = 'Ozet: insert=' . $stats['insert'] . ' update=' . $stats['update'] . ' skip=' . $stats['skip'] . ' error=' . $stats['error'];
    if ($dryRun) $lines[] = 'DRY-RUN: hicbir degisiklik yazilmadi.';

    return array('ok' => true, 'stats' => $stats, 'lines' => $lines, 'from' => $fromDate, 'project_id' => $projectId, 'dry_run' => $dryRun);
}
