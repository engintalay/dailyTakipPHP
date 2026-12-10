<?php
/**
 * JSON -> PostgreSQL migration runner (guvenli)
 *
 * Kullanim:
 *   php migrate_run.php                   Kontrol + yedek + migration + dogrulama
 *   php migrate_run.php --dry-run         Sadece kontrol eder, hicbir sey degistirmez
 *   php migrate_run.php --skip-db-backup  pg_dump yedegini atlar (onerilmez)
 *   php migrate_run.php --data-dir=/yol   JSON kaynak klasoru (varsayilan: ./data/)
 *   php migrate_run.php --project=slug    Hedef proje slug'i (varsayilan: kovusturma)
 *   php migrate_run.php --truncate --yes  Aktarim oncesi tablolari bosaltir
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
$skipDbBackup = in_array('--skip-db-backup', $argv, true);
$doTruncate = in_array('--truncate', $argv, true);
$assumeYes = in_array('--yes', $argv, true) || in_array('-y', $argv, true);

$dataDir = cli_arg_value($argv, 'data-dir');
if ($dataDir === null || $dataDir === '') {
    $dataDir = __DIR__ . '/data/';
}
if (substr($dataDir, -1) !== '/') {
    $dataDir .= '/';
}
if (!is_dir($dataDir)) {
    exit("HATA: JSON klasoru bulunamadi: $dataDir\n");
}

$projectSlug = cli_arg_value($argv, 'project');
if ($projectSlug === null || $projectSlug === '') {
    $projectSlug = 'kovusturma';
}

$backupRoot = __DIR__ . '/backups';

$requiredTables = array(
    'projects', 'users', 'project_members', 'daily_notes', 'daily_statuses',
    'attendances', 'todos', 'on_call', 'on_call_team', 'holidays', 'jira_tasks',
    'evaluation_periods', 'evaluation_criteria', 'evaluations'
);

$jsonMap = array(
    'users.json' => 'users',
    'daily_notes.json' => 'daily_notes',
    'daily_statuses.json' => 'daily_statuses',
    'attendances.json' => 'attendances',
    'todos.json' => 'todos',
    'holidays.json' => 'holidays',
    'jira_tasks.json' => 'jira_tasks',
    'evaluation_periods.json' => 'evaluation_periods',
    'evaluation_criteria.json' => 'evaluation_criteria',
    'evaluations.json' => 'evaluations'
);

// Tables carrying project_id (users are global, holidays may be global)
$projectScopedTables = array(
    'daily_notes', 'daily_statuses', 'attendances', 'todos',
    'jira_tasks', 'evaluation_periods', 'evaluation_criteria', 'evaluations'
);

$errorCount = 0;

function pf_say($msg) { echo $msg . "\n"; }
function pf_ok($msg) { pf_say('  OK   ' . $msg); }
function pf_warn($msg) { pf_say('  WARN ' . $msg); }
function pf_fail($msg) {
    global $errorCount;
    $errorCount++;
    pf_say('  FAIL ' . $msg);
}
function pf_abort($msg) {
    pf_fail($msg);
    pf_say('');
    pf_say('Islem durduruldu. Hicbir veri degistirilmedi.');
    exit(1);
}

pf_say('=== dailyTakip migration' . ($dryRun ? ' (DRY-RUN)' : '') . ' ===');
pf_say('');

// ---------------------------------------------------------------
pf_say('[1/7] PHP ortami');
pf_ok('PHP ' . PHP_VERSION);
if (version_compare(PHP_VERSION, '7.0.0', '<')) {
    pf_abort('PHP 7.0 veya ustu gerekli');
}
if (!extension_loaded('pdo_pgsql')) {
    pf_abort('pdo_pgsql yuklu degil (php -m | grep pgsql). Eklentiyi kurup tekrar deneyin.');
}
pf_ok('pdo_pgsql yuklu');

// ---------------------------------------------------------------
pf_say('[2/7] Konfigurasyon');
require_once __DIR__ . '/config.php';
if (!defined('DB_TYPE') || DB_TYPE !== 'pgsql') {
    pf_abort("config.php icinde DB_TYPE 'pgsql' olmali");
}
pf_ok('DB: ' . DB_USER . '@' . DB_HOST . ':' . DB_PORT . '/' . DB_NAME);

// ---------------------------------------------------------------
pf_say('[3/7] Veritabani baglantisi ve tablolar');
try {
    $pdo = new PDO(
        'pgsql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME,
        DB_USER,
        DB_PASS,
        array(PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION)
    );
} catch (PDOException $e) {
    pf_abort('Baglanti kurulamadi: ' . $e->getMessage() . ' (sudo ./db_init.sh calistirildi mi, sifre dogru mu?)');
}
pf_ok('Baglanti basarili');

$existing = $pdo->query("SELECT table_name FROM information_schema.tables WHERE table_schema = 'public'")
    ->fetchAll(PDO::FETCH_COLUMN);
$missingTables = array_diff($requiredTables, $existing);
if (!empty($missingTables)) {
    pf_abort('Eksik tablolar: ' . implode(', ', $missingTables) . ' (once sudo ./db_init.sh)');
}
pf_ok(count($requiredTables) . ' tablo mevcut');

$notOwned = $pdo->prepare(
    "SELECT tablename FROM pg_tables WHERE schemaname = 'public' AND tableowner <> ?"
);
$notOwned->execute(array(DB_USER));
$notOwnedTables = $notOwned->fetchAll(PDO::FETCH_COLUMN);
if (!empty($notOwnedTables)) {
    pf_abort('Sahibi ' . DB_USER . ' olmayan tablolar: ' . implode(', ', $notOwnedTables)
        . ' (postgres ile ALTER TABLE ... OWNER TO ' . DB_USER . ' calistirin)');
}
pf_ok('Tablo sahipligi ' . DB_USER . ' kullanicisinda');

// ---------------------------------------------------------------
pf_say('[4/7] Sema kontrolu (daily_statuses.type)');
$checks = $pdo->query(
    "SELECT conname, pg_get_constraintdef(oid) AS def FROM pg_constraint
     WHERE conrelid = 'daily_statuses'::regclass AND contype = 'c'"
)->fetchAll(PDO::FETCH_ASSOC);
$typeCheckNames = array();
$hasLeave = false;
foreach ($checks as $c) {
    if (strpos($c['def'], 'OFFICE') !== false) {
        $typeCheckNames[] = $c['conname'];
        if (strpos($c['def'], "'LEAVE'") !== false) {
            $hasLeave = true;
        }
    }
}
if ($hasLeave) {
    pf_ok('LEAVE durumu izinli');
} else {
    pf_warn('daily_statuses.type kisitinda LEAVE yok, yedekten sonra duzeltilecek');
}

// ---------------------------------------------------------------
pf_say('[5/7] Proje ve JSON verileri');
$stmt = $pdo->prepare('SELECT id FROM projects WHERE slug = ?');
$stmt->execute(array($projectSlug));
$projectId = $stmt->fetchColumn();
if (!$projectId) {
    pf_abort("'$projectSlug' slug'li proje yok (sudo ./db_init.sh bunu olusturur)");
}
pf_ok("Proje bulundu: $projectSlug (id=$projectId)");

$jsonCounts = array();
$jsonRecords = array();
foreach ($jsonMap as $file => $table) {
    $path = $dataDir . $file;
    if (!file_exists($path)) {
        pf_warn("$file yok, bu tablo atlanacak");
        continue;
    }
    $data = json_decode(file_get_contents($path), true);
    if (!is_array($data)) {
        pf_fail("$file gecerli bir JSON dizisi degil");
        continue;
    }
    $jsonCounts[$table] = count($data);
    $jsonRecords[$table] = $data;
    pf_ok(sprintf('%-24s %d kayit', $file, count($data)));
}

foreach ($projectScopedTables as $table) {
    $n = $pdo->prepare("SELECT COUNT(*) FROM $table WHERE project_id = ?");
    $n->execute(array($projectId));
    $existingCount = (int)$n->fetchColumn();
    if ($existingCount > 0 && !$doTruncate) {
        pf_warn("$table icinde bu projede zaten $existingCount kayit var (ID'ler atlanir, tekrar aktarilmaz)");
    }
}

if ($errorCount > 0) {
    pf_say('');
    pf_say("$errorCount kontrol basarisiz. Islem durduruldu.");
    exit(1);
}

if ($dryRun) {
    pf_say('');
    pf_say('Dry-run tamamlandi. Hicbir sey degistirilmedi.');
    exit(0);
}

// ---------------------------------------------------------------
pf_say('[6/7] Yedek');
$stamp = date('Ymd_His');
$backupDir = $backupRoot . '/' . $stamp;
if (!is_dir($backupDir) && !mkdir($backupDir, 0755, true)) {
    pf_abort("Yedek klasoru olusturulamadi: $backupDir");
}
$copied = 0;
foreach (glob($dataDir . '*') as $f) {
    if (is_file($f) && copy($f, $backupDir . '/' . basename($f))) {
        $copied++;
    }
}
pf_ok("JSON yedegi: $backupDir ($copied dosya)");

if ($skipDbBackup) {
    pf_warn('DB yedegi --skip-db-backup ile atlandi');
} else {
    $dumpFile = $backupDir . '/db_' . DB_NAME . '.sql';
    $cmd = 'PGPASSWORD=' . escapeshellarg(DB_PASS) . ' pg_dump'
        . ' -h ' . escapeshellarg(DB_HOST)
        . ' -p ' . (int)DB_PORT
        . ' -U ' . escapeshellarg(DB_USER)
        . ' ' . escapeshellarg(DB_NAME)
        . ' > ' . escapeshellarg($dumpFile) . ' 2>&1';
    $output = array();
    $rc = 0;
    exec($cmd, $output, $rc);
    if ($rc !== 0 || !file_exists($dumpFile) || filesize($dumpFile) === 0) {
        pf_abort('pg_dump basarisiz (' . implode(' ', $output) . '). DB yedegi olmadan devam edilmez. --skip-db-backup ile atlanabilir.');
    }
    pf_ok("DB yedegi: $dumpFile");
}

if (!$hasLeave) {
    $pdo->beginTransaction();
    try {
        foreach ($typeCheckNames as $name) {
            $pdo->exec("ALTER TABLE daily_statuses DROP CONSTRAINT IF EXISTS \"$name\"");
        }
        $pdo->exec(
            "ALTER TABLE daily_statuses ADD CONSTRAINT daily_statuses_type_check
             CHECK (type IN ('OFFICE', 'REMOTE', 'LEAVE', 'HOLIDAY', 'SICK'))"
        );
        $pdo->commit();
        pf_ok('daily_statuses.type kisiti guncellendi (LEAVE eklendi)');
    } catch (PDOException $e) {
        $pdo->rollBack();
        pf_abort('Sema guncellenemedi: ' . $e->getMessage());
    }
}

// ---------------------------------------------------------------
if ($doTruncate) {
    if (!$assumeYes) {
        pf_abort('--truncate icin --yes (veya -y) gerekli. Bu islem tum verileri siler.');
    }
    pf_say('[6.5/7] Tablolar bosaltiliyor (--truncate)');
    $truncateTables = array(
        'evaluations', 'evaluation_criteria', 'evaluation_periods',
        'jira_tasks', 'holidays', 'on_call', 'on_call_team',
        'todos', 'attendances', 'daily_statuses', 'daily_notes',
        'project_members', 'users'
    );
    try {
        $pdo->exec('TRUNCATE TABLE ' . implode(', ', $truncateTables) . ' RESTART IDENTITY CASCADE');
        pf_ok('Tablolar bosaltildi: ' . implode(', ', $truncateTables));
    } catch (PDOException $e) {
        pf_abort('TRUNCATE basarisiz: ' . $e->getMessage());
    }
}

// ---------------------------------------------------------------
pf_say('[7/7] Migration ve dogrulama');
if (!defined('DATA_DIR')) {
    define('DATA_DIR', $dataDir);
}
if (!defined('MIGRATION_PROJECT_SLUG')) {
    define('MIGRATION_PROJECT_SLUG', $projectSlug);
}
require __DIR__ . '/migrate_to_postgres.php';

pf_say('');
pf_say('--- Dogrulama ---');
$verifyErrors = 0;
// Migration keeps original IDs for these tables
$idPreservedTables = array(
    'users', 'daily_notes', 'daily_statuses', 'attendances', 'todos', 'jira_tasks',
    'evaluation_periods', 'evaluation_criteria', 'evaluations'
);
foreach ($jsonRecords as $table => $records) {
    if ($table === 'holidays') {
        continue;
    }
    if (in_array($table, $idPreservedTables, true)) {
        $lookup = $pdo->prepare("SELECT 1 FROM $table WHERE id = ?");
        $missing = 0;
        foreach ($records as $r) {
            if (!isset($r['id'])) continue;
            $lookup->execute(array($r['id']));
            if (!$lookup->fetchColumn()) {
                $missing++;
            }
        }
        if ($missing > 0) {
            pf_fail("$table: $missing kayit veritabaninda bulunamadi");
            $verifyErrors++;
        } else {
            pf_ok("$table: tum ID'ler mevcut (" . count($records) . ')');
        }
    } elseif (in_array($table, $projectScopedTables, true)) {
        $n = $pdo->prepare("SELECT COUNT(*) FROM $table WHERE project_id = ?");
        $n->execute(array($projectId));
        $dbCount = (int)$n->fetchColumn();
        if ($dbCount < count($records)) {
            pf_warn("$table: JSON " . count($records) . ", veritabani $dbCount");
        } else {
            pf_ok("$table: $dbCount kayit");
        }
    }
}

pf_say('');
if ($verifyErrors > 0) {
    pf_say("Migration tamamlandi ama $verifyErrors tablo dogrulamayi gecemedi. Yedekten geri donulebilir: $backupDir");
    exit(1);
}
pf_say("Migration basariyla tamamlandi. Yedek: $backupDir");
exit(0);
