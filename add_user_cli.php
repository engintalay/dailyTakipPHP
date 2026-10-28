<?php
/**
 * Konsol (CLI) kullanıcı ekleme scripti
 *
 * Kullanim:  php add_user_cli.php
 *
 * - Yeni kullanici olusturur (tum roller: SUPER_ADMIN, PROJECT_MANAGER,
 *   COORDINATOR, MEMBER, VIEWER)
 * - Mevcut bir kullaniciyi bir projeye ekler / rol atar
 * - Yalnizca komut satirindan calisir
 */

if (php_sapi_name() !== 'cli') {
    exit("Bu script yalnizca komut satirindan calistirilir.\n");
}

require_once __DIR__ . '/config.php';
require_once __DIR__ . '/includes/db.php';

/* ------------------------------ helpers ------------------------------ */

function cli_line($prompt, $default = '') {
    if ($default !== '') {
        echo $prompt . ' [' . $default . ']: ';
    } else {
        echo $prompt . ': ';
    }
    $line = fgets(STDIN);
    if ($line === false) {
        echo "\n";
        exit(0);
    }
    $line = rtrim($line, "\r\n");
    if ($line === '' && $default !== '') {
        return $default;
    }
    return $line;
}

function cli_hidden($prompt) {
    echo $prompt . ': ';
    $stty = shell_exec('stty -g < /dev/tty 2>/dev/null');
    if ($stty) {
        shell_exec('stty -echo < /dev/tty');
    }
    $line = fgets(STDIN);
    if ($stty) {
        shell_exec('stty ' . trim($stty) . ' < /dev/tty');
    }
    echo "\n";
    return ($line === false) ? '' : rtrim($line, "\r\n");
}

function cli_choice($prompt, $options, $defaultKey = null) {
    // $options: array(key => label)
    echo $prompt . "\n";
    $keys = array_keys($options);
    $i = 1;
    $keyByIndex = array();
    foreach ($options as $key => $label) {
        echo "  $i) $label\n";
        $keyByIndex[$i] = $key;
        $i++;
    }
    $defaultIndex = 1;
    if ($defaultKey !== null) {
        $pos = array_search($defaultKey, $keys, true);
        if ($pos !== false) {
            $defaultIndex = $pos + 1;
        }
    }
    $answer = cli_line("Secim (1-" . count($options) . ")", $defaultIndex);
    $n = (int)$answer;
    if (!isset($keyByIndex[$n])) {
        return null;
    }
    return $keyByIndex[$n];
}

/* ------------------------------- start ------------------------------- */

echo "=== dailyTakip - Kullanici Ekleme (CLI) ===\n\n";

try {
    $pdo = db_pdo_connect();
} catch (Exception $e) {
    fwrite(STDERR, "Veritabani baglanti hatasi: " . $e->getMessage() . "\n");
    exit(1);
}

$ROLE_LABELS = array(
    'SUPER_ADMIN'    => 'Super Admin (idari - proje yonetimi + kullanici yonetimi)',
    'PROJECT_MANAGER' => 'Proje Yoneticisi',
    'COORDINATOR'    => 'Koordinator',
    'MEMBER'         => 'Kullanici',
    'VIEWER'         => 'Salt Okunur',
);

$projects = db_pdo_get_all_projects();

while (true) {
    $action = cli_choice(
        "\nNe yapmak istiyorsunuz?",
        array(
            'new'  => 'Yeni kullanici ekle',
            'add'  => 'Mevcut kullaniciyi projeye ekle / rol ata',
            'list' => 'Projeyi ve uye sayisini goster',
            'quit' => 'Cikis',
        ),
        'new'
    );

    if ($action === null || $action === 'quit') {
        echo "Cikis yapildi.\n";
        exit(0);
    }

    if ($action === 'list') {
        if (empty($projects)) {
            echo "! Hic aktif proje yok. Once bir proje olusturun.\n";
            continue;
        }
        foreach ($projects as $p) {
            $c = $pdo->prepare("SELECT COUNT(*) FROM project_members WHERE project_id = ?");
            $c->execute(array($p['id']));
            printf("  id=%d slug=%-20s %-30s %d uye%s\n",
                $p['id'], $p['slug'], $p['name'], (int)$c->fetchColumn(),
                ((bool)$p['is_active']) ? '' : ' (PASIF)');
        }
        continue;
    }

    if ($action === 'new') {
        // ---- Ad ----
        $name = '';
        while ($name === '') {
            $name = trim(cli_line('Ad Soyad'));
            if ($name === '') echo "! Ad bos olamaz\n";
        }

        // ---- E-posta ----
        $email = '';
        while ($email === '') {
            $email = strtolower(trim(cli_line('E-posta')));
            if (!filter_var($email, FILTER_VALIDATE_EMAIL)) {
                echo "! Gecerli bir e-posta girin\n";
                $email = '';
                continue;
            }
            if (getUserByEmail($email)) {
                echo "! Bu e-posta zaten kayitli: $email\n";
                $email = '';
            }
        }

        // ---- Sifre ----
        $password = '';
        while ($password === '') {
            $password = cli_hidden('Sifre (gizli giris)');
            if (strlen($password) < 6) {
                echo "! Sifre en az 6 karakter olmali\n";
                $password = '';
                continue;
            }
            $confirm = cli_hidden('Sifre (tekrar)');
            if ($password !== $confirm) {
                echo "! Sifreler uyusmuyor, tekrar deneyin\n";
                $password = '';
            }
        }

        // ---- Rol ----
        $role = cli_choice('Rol', $ROLE_LABELS, 'MEMBER');
        if ($role === null) {
            echo "Islem iptal edildi.\n";
            continue;
        }

        // ---- Proje (SUPER_ADMIN disinda zorunlu) ----
        $projectId = 0;
        if ($role !== 'SUPER_ADMIN') {
            if (empty($projects)) {
                echo "! Hic aktif proje yok; kullanici projesiz olusturulamaz.\n";
                continue;
            }
            $projOptions = array();
            foreach ($projects as $p) {
                if (!(bool)$p['is_active']) continue;
                $projOptions[(int)$p['id']] = $p['name'] . ' (' . $p['slug'] . ')';
            }
            $projectId = (int)cli_choice('Hangi projeye eklensin?', $projOptions, (int)key($projOptions));
            if ($projectId <= 0) {
                echo "Islem iptal edildi.\n";
                continue;
            }
        }

        // ---- Ozet + onay ----
        echo "\n--- Ozet ---\n";
        echo "  Ad     : $name\n";
        echo "  E-posta: $email\n";
        echo "  Rol    : " . $ROLE_LABELS[$role] . "\n";
        echo "  Proje  : " . ($role === 'SUPER_ADMIN'
            ? '(SUPER_ADMIN - projeye atanmaz)'
            : $projOptions[$projectId]) . "\n";

        if (strtolower(cli_line('Onayliyor musunuz? (e/h)', 'e')) !== 'e') {
            echo "Islem iptal edildi.\n";
            continue;
        }

        // createUser icin aktif proje baglamini set et
        if (!isset($_SESSION)) $_SESSION = array();
        $_SESSION['project_id'] = $projectId;

        try {
            $result = createUser($name, $email, $password, $role);
            if (isset($result['error'])) {
                echo "! Hata: " . $result['error'] . "\n";
                continue;
            }
            echo "\n✓ Kullanici olusturuldu: {$result['name']} (id={$result['id']})\n";
            if ($role !== 'SUPER_ADMIN') {
                echo "  Proje uyeligi eklendi (rol: " . _pdo_member_role($role) . ")\n";
            }
        } catch (Exception $e) {
            echo "! Olusturma hatasi: " . $e->getMessage() . "\n";
        }
        continue;
    }

    if ($action === 'add') {
        if (empty($projects)) {
            echo "! Hic aktif proje yok.\n";
            continue;
        }
        $email = strtolower(trim(cli_line('Kullanici e-postasi')));
        $user = getUserByEmail($email);
        if (!$user) {
            echo "! Bu e-posta ile kayitli kullanici yok: $email\n";
            continue;
        }
        $projOptions = array();
        foreach ($projects as $p) {
            if (!(bool)$p['is_active']) continue;
            $projOptions[(int)$p['id']] = $p['name'] . ' (' . $p['slug'] . ')';
        }
        $projectId = (int)cli_choice('Hangi projeye eklensin?', $projOptions, (int)key($projOptions));
        if ($projectId <= 0) {
            echo "Islem iptal edildi.\n";
            continue;
        }
        $memberRole = cli_choice('Proje ici rol', array(
            'PROJECT_MANAGER' => $ROLE_LABELS['PROJECT_MANAGER'],
            'COORDINATOR'     => $ROLE_LABELS['COORDINATOR'],
            'MEMBER'          => $ROLE_LABELS['MEMBER'],
            'VIEWER'          => $ROLE_LABELS['VIEWER'],
        ), 'MEMBER');
        if ($memberRole === null) {
            echo "Islem iptal edildi.\n";
            continue;
        }

        try {
            $existing = db_pdo_fetch(
                "SELECT id FROM project_members WHERE project_id = ? AND user_id = ?",
                array($projectId, $user['id'])
            );
            if ($existing) {
                db_pdo_query(
                    "UPDATE project_members SET role = ? WHERE project_id = ? AND user_id = ?",
                    array($memberRole, $projectId, $user['id'])
                );
                echo "✓ Mevcut uyelik guncellendi (rol: $memberRole)\n";
            } else {
                db_pdo_query(
                    "INSERT INTO project_members (project_id, user_id, role) VALUES (?, ?, ?)",
                    array($projectId, $user['id'], $memberRole)
                );
                echo "✓ Kullanici projeye eklendi (rol: $memberRole)\n";
            }
        } catch (Exception $e) {
            echo "! Hata: " . $e->getMessage() . "\n";
        }
    }
}
