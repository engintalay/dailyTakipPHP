<?php
/**
 * SUPER_ADMIN hesabini garanti eder ve sifresini sifirlar.
 *
 * Kullanim:
 *   php superAdminReset.php
 *   php superAdminReset.php --email=superadmin@gelirler.gov.tr --name="Super Admin"
 *   php superAdminReset.php --password=Ankara123 --dry-run
 *
 * Davranis:
 *   - global_role = 'SUPER_ADMIN' olan hesap yoksa olusturur.
 *   - Varsa sifresini varsayilan (Ankara123) yapar ve hesabi aktiflestirir.
 *   - Birden fazla SUPER_ADMIN varsa hepsinin sifresini sifirlar.
 *
 * Yalnizca komut satirindan calisir.
 */

if (php_sapi_name() !== 'cli') {
    exit("Bu script yalnizca komut satirindan calistirilabilir.\n");
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/db.php';

define('SUPERADMIN_DEFAULT_EMAIL', 'superadmin@gelirler.gov.tr');
define('SUPERADMIN_DEFAULT_NAME', 'Super Admin');
define('SUPERADMIN_DEFAULT_PASSWORD', 'Ankara123');

function sa_arg_value($argv, $name) {
    $prefix = '--' . $name . '=';
    foreach ($argv as $arg) {
        if (strpos($arg, $prefix) === 0) {
            return substr($arg, strlen($prefix));
        }
    }
    return null;
}

$dryRun = in_array('--dry-run', $argv, true);

$email = sa_arg_value($argv, 'email');
if ($email === null || trim($email) === '') {
    $email = SUPERADMIN_DEFAULT_EMAIL;
}
$email = strtolower(trim($email));

$name = sa_arg_value($argv, 'name');
if ($name === null || trim($name) === '') {
    $name = SUPERADMIN_DEFAULT_NAME;
}
$name = trim($name);

$password = sa_arg_value($argv, 'password');
if ($password === null || $password === '') {
    $password = SUPERADMIN_DEFAULT_PASSWORD;
}

echo "=== dailyTakip - SUPER_ADMIN sifirlama" . ($dryRun ? ' (DRY-RUN)' : '') . " ===\n\n";

if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
    fwrite(STDERR, "HATA: Gecersiz e-posta: $email\n");
    exit(1);
}
if (strlen($password) < 6) {
    fwrite(STDERR, "HATA: Sifre en az 6 karakter olmali.\n");
    exit(1);
}

try {
    if (!db_pdo_init()) {
        fwrite(STDERR, "HATA: Veritabani hazir degil (projects tablosu yok).\n");
        fwrite(STDERR, "Once semayi kurun: sudo ./db_init.sh\n");
        exit(1);
    }
    $pdo = db_pdo_connect();
} catch (Exception $e) {
    fwrite(STDERR, "HATA: Veritabani baglantisi kurulamadi: " . $e->getMessage() . "\n");
    exit(1);
}

$superAdmins = db_pdo_fetchAll(
    "SELECT id, name, email, is_active FROM users WHERE global_role = 'SUPER_ADMIN' ORDER BY created_at, id"
);

$hash = passwordHash($password);
$created = 0;
$updated = 0;

try {
    $pdo->beginTransaction();

    if (empty($superAdmins)) {
        // Ayni e-posta ile baska rolde kullanici var mi?
        $existing = db_pdo_get_user_by_email($email);
        if ($existing) {
            echo "! '$email' e-postasi zaten kayitli (id={$existing['id']}).\n";
            echo "  Hesap SUPER_ADMIN yapilacak ve sifresi sifirlanacak.\n";
            if (!$dryRun) {
                db_pdo_query(
                    "UPDATE users SET global_role = 'SUPER_ADMIN', password_hash = ?, is_active = true WHERE id = ?",
                    array($hash, $existing['id'])
                );
            }
            $updated++;
        } else {
            echo "SUPER_ADMIN hesabi bulunamadi, olusturuluyor...\n";
            if (!$dryRun) {
                $id = generateId();
                db_pdo_create_user($id, $name, $email, $hash, 'SUPER_ADMIN', 'PROGRAMMER');
                echo "  ✓ Olusturuldu: $name <$email> (id=$id)\n";
            } else {
                echo "  [dry-run] Olusturulacak: $name <$email>\n";
            }
            $created++;
        }
    } else {
        echo "Mevcut SUPER_ADMIN hesap(lari):\n";
        foreach ($superAdmins as $sa) {
            echo "  - {$sa['name']} <{$sa['email']}> (id={$sa['id']}, aktif=" . (!empty($sa['is_active']) ? 'evet' : 'hayir') . ")\n";
        }
        echo "\nSifre sifirlaniyor...\n";
        foreach ($superAdmins as $sa) {
            if (!$dryRun) {
                db_pdo_query(
                    "UPDATE users SET password_hash = ?, is_active = true WHERE id = ?",
                    array($hash, $sa['id'])
                );
            }
            echo "  ✓ {$sa['email']} -> sifre guncellendi, hesap aktif\n";
            $updated++;
        }
    }

    if ($dryRun) {
        $pdo->rollBack();
        echo "\n[dry-run] Hicbir degisiklik yazilmadi.\n";
    } else {
        $pdo->commit();
    }
} catch (Exception $e) {
    if ($pdo->inTransaction()) {
        $pdo->rollBack();
    }
    fwrite(STDERR, "\nHATA: Islem basarisiz, degisiklikler geri alindi: " . $e->getMessage() . "\n");
    exit(1);
}

echo "\n=== Ozet ===\n";
echo "  Olusturulan : $created\n";
echo "  Guncellenen : $updated\n";
echo "  E-posta     : $email\n";
echo "  Sifre       : " . ($dryRun ? '(dry-run)' : $password) . "\n";
echo "\nGiris icin: $email / $password\n";
echo "Guvenlik: giris yaptiktan sonra sifreyi degistirin.\n";

exit(0);
