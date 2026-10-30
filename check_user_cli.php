<?php
/**
 * Konsol (CLI) kullanici diyagnostik scripti
 *
 * Kullanim:
 *   php check_user_cli.php                          // interaktif
 *   php check_user_cli.php <email> [sifre]          // parametreli
 *   php check_user_cli.php <email> --set-password   // sifreyi sifirla
 *
 * Bir kullanicinin giris yapabilmesi icin gereken her adimi kontrol eder:
 *   - kayit var mi, hangi id ile
 *   - is_active durumu
 *   - global_role / user_type
 *   - sifre hash'i dogrulaniyor mu (password_verify)
 *   - proje uyelikleri (project_members)
 *   - ekip baglantisi (coordinator_manager)
 *
 * Yalnizca komut satirindan calisir.
 */

if (php_sapi_name() !== 'cli') {
    exit("Bu script yalnizca komut satirindan calistirilir.\n");
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/db.php';

$email = isset($argv[1]) ? trim($argv[1]) : '';
$password = null;
$setPassword = false;

for ($i = 2; $i < $argc; $i++) {
    if ($argv[$i] === '--set-password') {
        $setPassword = true;
    } else {
        $password = $argv[$i];
    }
}

if ($email === '') {
    echo "E-posta: ";
    $email = rtrim(fgets(STDIN), "\r\n");
}
$email = strtolower(trim($email));

if ($password === null && !$setPassword) {
    echo "Sifre (kontrol icin, istege bagli - Enter ile atla): ";
    $line = rtrim(fgets(STDIN), "\r\n");
    if ($line !== '') $password = $line;
}
if ($setPassword) {
    echo "Yeni sifre: ";
    $line = rtrim(fgets(STDIN), "\r\n");
    if ($line === '') {
        exit("Sifre bos olamaz.\n");
    }
    $password = $line;
}

echo "========================================\n";
echo "Kullanici kontrol: " . $email . "\n";
echo "========================================\n";

/* 1) Kayit var mi? (buyuk/kucuk harf duyarsiz) */
$row = db_pdo_fetch(
    "SELECT id, name, email, is_active, global_role, user_type, password_hash, created_at
     FROM users WHERE LOWER(email) = LOWER(?) LIMIT 1",
    array($email)
);

if (!$row) {
    echo "[X] BU E-POSTA ILE KAYITLI KULLANICI YOK.\n";
    echo "    -> Kullanici hic olusturulmamis olabilir (olusturma hatasi).\n";
    echo "    -> Eklemek icin: php add_user_cli.php\n";
    exit(1);
}

echo "[OK] Kayit bulundu\n";
echo "     id         : " . $row['id'] . "\n";
echo "     isim       : " . $row['name'] . "\n";
echo "     e-posta    : " . $row['email'] . "\n";
echo "     olusturma  : " . $row['created_at'] . "\n";

/* 2) Aktif mi? */
if ($row['is_active'] === true || $row['is_active'] === 't' || $row['is_active'] === '1' || $row['is_active'] === 1) {
    echo "[OK] is_active = true\n";
} else {
    echo "[X]  is_active = FALSE - pasif kullanicilar giris yapamaz!\n";
    if ($setPassword) {
        db_pdo_query("UPDATE users SET is_active = true WHERE id = ?", array($row['id']));
        echo "     -> Duzeltildi (is_active = true yapildi).\n";
    } else {
        echo "     -> Duzeltmek icin: php check_user_cli.php " . $email . " --set-password\n";
    }
}

/* 3) Roller */
echo "[--] global_role : " . ($row['global_role'] !== null && $row['global_role'] !== '' ? $row['global_role'] : '(yok - proje rolune bakilir)') . "\n";
echo "[--] user_type   : " . ($row['user_type'] !== null && $row['user_type'] !== '' ? $row['user_type'] : '(yok)') . "\n";

/* 4) Sifre kontrolu */
if ($setPassword) {
    $hash = password_hash($password, PASSWORD_BCRYPT, array('cost' => 12));
    db_pdo_query("UPDATE users SET password_hash = ? WHERE id = ?", array($hash, $row['id']));
    echo "[OK] Sifre guncellendi (bcrypt cost=12).\n";
} elseif ($password !== null) {
    if (password_verify($password, $row['password_hash'])) {
        echo "[OK] Sifre dogrulandi (password_verify=true).\n";
        echo "     -> Demek ki sorun sifredegil; asagidaki diger maddelere bakin.\n";
    } else {
        echo "[X]  SIFRE HATALI (password_verify=false).\n";
        echo "     -> Hash onizleme: " . substr($row['password_hash'], 0, 20) . "...\n";
        echo "     -> Sifreyi sifirlamak icin: php check_user_cli.php " . $email . " --set-password\n";
    }
} else {
    echo "[--] Sifre kontrolu atlandi.\n";
}

/* 5) Proje uyelikleri */
$memberships = db_pdo_fetchAll(
    "SELECT pm.project_id, pm.role, p.name AS project_name, p.is_active AS project_active
     FROM project_members pm
     JOIN projects p ON p.id = pm.project_id
     WHERE pm.user_id = ?
     ORDER BY pm.project_id",
    array($row['id'])
);

if (empty($memberships)) {
    echo "[X]  PROJE UYELIGI YOK - kullanici sisteme girse bile bos ekran gorur.\n";
    echo "     -> Eklemek icin: php add_user_cli.php (proje ve rol atayin)\n";
} else {
    echo "[OK] Proje uyelikleri (" . count($memberships) . "):\n";
    foreach ($memberships as $m) {
        echo "     - proje " . $m['project_id'] . " (" . $m['project_name'] . ") rol="
            . $m['role'] . ($m['project_active'] ? "" : " [PROJE PASIF!]") . "\n";
    }
}

/* 6) Ekip baglantisi */
$team = db_pdo_fetchAll(
    "SELECT cm.coordinator_user_id, u.name AS coordinator_name
     FROM coordinator_manager cm
     JOIN users u ON u.id = cm.coordinator_user_id
     WHERE cm.manager_user_id = ?",
    array($row['id'])
);
if (!empty($team)) {
    echo "[--] Ekip lideri: " . $team[0]['coordinator_name'] . " (" . $team[0]['coordinator_user_id'] . ")\n";
}

echo "========================================\n";
echo "Giris akisi ozeti:\n";
$canLogin = true;
$isActive = ($row['is_active'] === true || $row['is_active'] === 't' || $row['is_active'] === '1' || $row['is_active'] === 1);
if (!$isActive) $canLogin = false;
echo "  - Giris (sifre+aktif) : " . ($canLogin ? "Evet" : "HAYIR (pasif)") . "\n";
echo "  - Proje uyeligi       : " . (empty($memberships) ? "YOK" : count($memberships) . " proje") . "\n";
echo "========================================\n";
