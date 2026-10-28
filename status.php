<?php
/**
 * Durum kontrol scripti - hangi backend kullanılıyor, veriler nerede.
 * Kullanim: php status.php
 */

if (php_sapi_name() !== 'cli') {
    exit("Yalnizca komut satirindan calistirilir.\n");
}

require __DIR__ . '/config.php';
require __DIR__ . '/includes/db.php';

echo "=== dailyTakip durum raporu ===\n\n";

$backend = (defined('DB_TYPE') && DB_TYPE === 'pgsql') ? 'PostgreSQL (PDO)' : 'JSON dosya';
echo "Backend   : $backend\n";
echo "DB_TYPE   : " . DB_TYPE . "\n";

try {
    $pdo = db_pdo_connect();
    echo "Baglanti : OK (" . DB_USER . '@' . DB_HOST . ':' . DB_PORT . '/' . DB_NAME . ")\n";
} catch (Exception $e) {
    echo "Baglanti : HATA - " . $e->getMessage() . "\n";
    exit(1);
}

echo "\n--- Veritabani kayit sayilari ---\n";
$tables = array('users', 'project_members', 'daily_notes', 'daily_statuses', 'attendances',
    'todos', 'on_call', 'on_call_team', 'holidays', 'jira_tasks',
    'evaluation_periods', 'evaluation_criteria', 'evaluations');
foreach ($tables as $t) {
    $n = (int)$pdo->query("SELECT COUNT(*) FROM $t")->fetchColumn();
    printf("  %-24s %d\n", $t, $n);
}

echo "\n--- Aktif proje ---\n";
foreach ($pdo->query("SELECT id, name, slug FROM projects ORDER BY id") as $p) {
    printf("  id=%d slug=%-20s %s\n", $p['id'], $p['slug'], $p['name']);
}

echo "\n--- JSON dosyalarinin son yazilma zamani ---\n";
echo "    (migration'dan sonra degismemis olmalari gerekir)\n";
$dataDir = __DIR__ . '/data/';
foreach (glob($dataDir . '*.json') as $f) {
    printf("  %-28s %s\n", basename($f), date('Y-m-d H:i:s', filemtime($f)));
}

echo "\n--- Sonraki istek icin not ---\n";
echo "  Web uygulamasinin da ayni backend'i kullandigini görmek icin\n";
echo "  bir sayfada veri ekleyip bu JSON dosyalarinin ZAMANININ degismedigini\n";
echo "  ve veritabanindaki sayinin arttigini kontrol edin.\n";
