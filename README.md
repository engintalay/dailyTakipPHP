# dailyTakip v2

Ekip daily takip sistemi: günlük notlar, durum takibi, katılım, todo işler, nöbet, Jira işleri ve personel değerlendirme. **v2 ile birlikte PostgreSQL tabanına ve çoklu proje yapısına geçilmiştir.**

---

## İçindekiler

1. [Özellikler](#1-özellikler)
2. [Mimari](#2-mimari)
3. [Gereksinimler](#3-gereksinimler)
4. [Kurulum](#4-kurulum)
   - [4.1 Veritabanı oluşturma](#41-veritabanı-oluşturma-db_initsh)
   - [4.2 JSON → PostgreSQL migration](#42-json--postgresql-migration-migrate_runphp)
   - [4.3 Yapılandırma (config.php)](#43-yapılandırma-configphp)
   - [4.4 Apache / PHP ayarları](#44-apache--php-ayarları)
   - [4.5 v2.1 yükseltmesi (user_type + ekipler)](#45-v21-yükseltmesi-user_type--ekipler)
5. [Kullanım](#5-kullanım)
   - [5.1 Roller ve yetkiler](#51-roller-ve-yetkiler)
   - [5.2 Ekranlar](#52-ekranlar)
   - [5.3 Çoklu proje](#53-çoklu-proje)
   - [5.4 Koordinatör ekipleri ve değerlendirmeler](#54-koordinatör-ekipleri-ve-değerlendirmeler)
6. [CLI Scriptleri](#6-cli-scriptleri)
   - [6.1 `migrate_run.php` — Güvenli migration](#61-migrate_runphp--güvenli-migration)
   - [6.2 `add_user_cli.php` — Konsoldan kullanıcı ekleme](#62-add_user_cliphp--konsoldan-kullanıcı-ekleme)
   - [6.3 `status.php` — Sistem durum raporu](#63-statusphp--sistem-durum-raporu)
7. [Sorun Giderme](#7-sorun-giderme)
8. [Güvenlik Notları](#8-güvenlik-notları)
9. [Dosya Yapısı](#9-dosya-yapısı)

---

## 1. Özellikler

- **Günlük notlar** — kullanıcı bazlı, tarih aralıklı not girişi ve görüntüleme
- **Durum takibi** — ofis / uzaktan / izin / raporlu durumları
- **Katılım** — günlük katılım kaydı
- **Todo işler** — görev oluşturma, atama, alt görev ve durum takibi
- **Nöbet** — nöbet ekibi ve tarih bazlı nöbet ataması
- **Jira işleri** — iş takibi (ASSIGNED / IN_PROGRESS / COMPLETED)
- **Personel değerlendirme** — dönem, kriter ve puanlama
- **Çoklu proje** — tek veritabanında projeler arası veri izolasyonu
- **Rol tabanlı yetkilendirme** — hiyerarşik roller, proje bazlı üyelik
- **Karanlık mod**, mobil uyumlu arayüz, CSRF korumalı formlar

## 2. Mimari

| Katman | v1 | v2 (güncel) |
|---|---|---|
| Depolama | JSON dosyaları (`data/*.json`) | **PostgreSQL** |
| Erişim | Doğrudan dosya I/O | `includes/db_pdo.php` (PDO) |
| Roller | ADMIN / MEMBER / VIEWER | SUPER_ADMIN → PROJECT_MANAGER → COORDINATOR → MEMBER / VIEWER |
| Proje | Tek | Çoklu (`projects`, `project_members`) |

**Backend seçici:** `includes/db.php` içinde `DB_TYPE` kontrol edilir:

- `DB_TYPE = 'pgsql'` → PDO/PostgreSQL (`db_pdo.php` + adapter) — **güncel ve desteklenen yol**
- `DB_TYPE` başka → eski JSON backend (`includes/db_json.php`) — yalnızca geri dönüş yedeği

Uygulama kodu (sayfalar, API) her zaman eski fonksiyon imzalarını kullanır (`getUserByEmail()`, `getDailyNotes()` vb.); adapter bu fonksiyonları PDO'ya yönlendirir. Legacy roller otomatik eşlenir:

- `ADMIN` → `COORDINATOR`
- Todo `DONE` ↔ `COMPLETED`
- Jira `ASSIGNED` ↔ `IN_PROGRESS`, `DONE` ↔ `COMPLETED`

## 3. Gereksinimler

- **PHP 7.x / 8.x** (test edilen: 7.3.33) — `pdo_pgsql` eklentisi zorunlu
- **PostgreSQL** 9.2+ (test edilen: 15)
- **Apache** (veya benzeri) + `mod_php` — CLI ve web PHP'sinin **aynı** `pdo_pgsql` eklentisine sahip olması gerekir

## 4. Kurulum

### 4.1 Veritabanı oluşturma (`db_init.sh`)

Veritabanını, DB kullanıcısını ve tabloları tek adımda oluşturur:

```bash
cd /var/www/html/dailyTakip
sudo ./db_init.sh
```

Script sorar/ortam değişkeninden alır:

| Değişken | Varsayılan | Açıklama |
|---|---|---|
| `DB_NAME` | `dailytakip` | Veritabanı adı |
| `DB_USER` | `dailytakip_user` | DB kullanıcı adı |
| `DB_PASS` | (sorulur / rastgele) | DB parolası |
| `PROJECT_NAME` | `Kovuşturma` | İlk proje adı |
| `PROJECT_SLUG` | `kovusturma` | İlk proje slug'ı |

```bash
# Örnek: parolayı elle vererek
sudo DB_PASS='guvenli-parola' ./db_init.sh
```

Çıktıda yazılan parolayı `config.php`'ye girmeyi unutmayın.

### 4.2 JSON → PostgreSQL migration (`migrate_run.php`)

Eski JSON verilerini (varsa) kontrollü biçimde aktarır. **7 aşamalı**: ön kontrol → JSON yedeği → `pg_dump` yedeği → aktarım → doğrulama.

```bash
# Önce sadece kontrol (hiçbir şey değiştirmez)
php migrate_run.php --dry-run

# Gerçek migration (yedekleri otomatik alır)
php migrate_run.php

# Farklı JSON klasörü + boş DB'ye tam aktarım
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --truncate --yes
```

- Yedekler `backups/<tarih>/` altına yazılır (JSON kopyası + `pg_dump`).
- Migration **idempotent**tir: aynı veriyi tekrar çalıştırmak çoğaltmaz, mevcut kayıtları atlar.
- Geçersiz referanslar (ör. silinmiş kullanıcıya ait nöbet ataması) atlanır ve raporlanır.
- Ayrıntılı kılavuz: [`MIGRATION.md`](MIGRATION.md)

### 4.3 Yapılandırma (`config.php`)

```php
define('DB_TYPE', 'pgsql');        // PostgreSQL backend
define('DB_HOST', '127.0.0.1');
define('DB_PORT', 5432);
define('DB_NAME', 'dailytakip');
define('DB_USER', 'dailytakip_user');
define('DB_PASS', '...');          // db_init.sh çıktısındaki parola
```

> ⚠️ `config.php` web kök dizininde duruyor. `.htaccess` ile erişime kapalı olduğundan emin olun (bkz. [Güvenlik Notları](#8-güvenlik-notları)).

### 4.4 Apache / PHP ayarları

Web tarafı PHP'sinin `pdo_pgsql` eklentisi **kurulu olmalıdır**. Doğrulama:

```bash
# CLI
php -r 'var_dump(extension_loaded("pdo_pgsql"));'

# Web (tarayıcıda geçici bir dosya ile)
echo '<?php var_dump(extension_loaded("pdo_pgsql"));' > /var/www/html/dailyTakip/_t.php
# tarayıcıdan aç, sonra silin
```

Eksikse (CentOS/RHEL + Remi):

```bash
sudo yum install php-pgsql --enablerepo='remi*'
sudo systemctl restart httpd
```

Farklı PHP kurulumu varsa (ör. CLI `php73-*` SCL, Apache farklı paket), `.so` dosyaları paylaşılabilir:

```bash
rpm -ql php73-php-pgsql | grep '\.so'
# Çıkan yollar:
echo 'extension=/opt/remi/php73/root/usr/lib64/php/modules/pgsql.so' | sudo tee /etc/php.d/20-pgsql.ini
echo 'extension=/opt/remi/php73/root/usr/lib64/php/modules/pdo_pgsql.so' | sudo tee /etc/php.d/30-pdo_pgsql.ini
sudo systemctl restart httpd
```

### 4.5 v2.1 yükseltmesi (user_type + ekipler)

v2.1'de kullanıcı tipi (`PROGRAMMER` / `ANALYST` / `OTHER`) ve koordinatör-ekip hiyerarşisi (`coordinator_manager`) kullanılmaya başlandı. Mevcut kurulumlarda yükseltme SQL'i:

```bash
sudo -u postgres psql -d dailytakip -f upgrade_v2_1.sql
```

- `users.user_type` eklenir; mevcut kullanıcıların tamamı `PROGRAMMER` işaretlenir.
- `coordinator_manager` tablosu yoksa oluşturulur (varsa dokunulmaz).

### 4.6 Yeni PostgreSQL sunucusuna geçiş (dump ile)

Tabloların yeni sunucuda olacağı bir dump'ınız varsa `db_init.sh`'i **çalıştırmayın** (şemayı tekrar oluşturur). Bunun yerine `setup_new_pg.sh`:

```bash
# 1) Kullanıcı (rol) + boş veritabanını oluştur (şifre sorar)
sudo ./setup_new_pg.sh init

# 2) Dump'ı yükle + tablo sahipliklerini kullanıcıya devret
sudo ./setup_new_pg.sh restore /yol/dailytakip.dump

# 3) (İsteğe bağlı) uygulama kullanıcısıyla bağlantı testi
DB_PASS=... ./setup_new_pg.sh test
```

- Dump formatı otomatik algılanır: `pg_restore` (özel format), `.gz` veya düz SQL.
- DB `UTF8` + template1'in locale'i ile oluşturulur (Türkçe karakter/`LOWER()` uyumu).
- Restore sonrası `owner-fix` çalıştığı için tüm tablolar `dailytakip_user`'a ait olur.
- Uzak sunucuda: `pg_hba.conf`'a `host dailytakip dailytakip_user <WEB_IP>/32 <md5|scram-sha-256>` satırı ekleyin, `postgresql.conf`'ta `listen_addresses = '*'`, sonra `sudo systemctl reload postgresql`.
- `config.php` içindeki `DB_HOST` (gerekirse), `DB_PASS` yeni değerlere güncellenmeli.

> Not: `upgrade_*..sql` gibi şema yükseltmelerini yeni sunucuda çalıştırdıysanız hemen `sudo ./setup_new_pg.sh owner-fix` çalıştırın; tabloları `postgres` oluşturmuşsa sahiplik uygulama kullanıcısına devredilir.

## 5. Kullanım

### 5.1 Roller ve yetkiler

```
SUPER_ADMIN      → idari: Proje Yönetimi + Kullanıcı Yönetimi (diğer ekranlar gizli)
    └── PROJECT_MANAGER   → proje genelinde yönetim (takip + raporlar + değerlendirme)
            └── COORDINATOR  → ekip koordinasyonu, yönetim ekranları
                    └── MEMBER     → günlük kullanım (not, durum, todo, kendi verileri)
                    └── VIEWER     → salt okunur
```

| Ekran | SUPER_ADMIN | PROJECT_MANAGER | COORDINATOR | MEMBER | VIEWER |
|---|:---:|:---:|:---:|:---:|:---:|
| Proje Yönetimi | ✔ | – | – | – | – |
| Kullanıcı Yönetimi | ✔ | – | – | – | – |
| Dashboard / Daily / Durum / Todo / Nöbet | – | ✔ | ✔ | ✔ | ✔ |
| Jira / Tatiller / Değerlendirme / Raporlar | – | ✔ | ✔ | – | – |

Roller **iki katmanlıdır**:

- `users.global_role` — kullanıcının global rolü
- `project_members.role` — kullanıcının **o proje içindeki** rolü (üyelik)

SUPER_ADMIN üye olarak eklenmez; sistemin tamamında (tüm projelerde) yetkilidir.

### 5.2 Ekranlar

| Ekran | Yol | Açıklama |
|---|---|---|
| Dashboard | `index.php` | Günlük özet: durumlar, notlar, katılım |
| Daily Notlar | `pages/daily.php` | Not ekleme / listeleme / arama |
| Todo İşler | `pages/todos.php` | Görevler, atamalar, alt görevler |
| Durum Takibi | `pages/status.php` | Ofis/uzaktan/izin durumları; takvimde hafta sonu (gri), resmi tatil (kırmızı 🎉) ve yarım gün tatili (turuncu 🕐) boyalı |
| Ekip Takvimi | `pages/team-status.php` | Tüm ekibin takvimi |
| Nöbet Takvimi | `pages/oncall.php` | Nöbet ekibi + atamalar |
| Katılım | `pages/attendance.php` | Katılım kayıtları |
| Arama | `pages/search.php` | Not / görev arama |
| Proje Yönetimi | `pages/admin/projects.php` | Proje oluştur, üye ekle/rol ata (SUPER_ADMIN) |
| Kullanıcı Yönetimi | `pages/admin/users.php` | Kullanıcı oluştur, rol ata (SUPER_ADMIN) |
| Tatiller | `pages/admin/holidays.php` | Proje / global tatil günleri; **Yarım gün** işaretlenebilir (`upgrade_holidays_half_day.sql` gerekli) |
| Jira İşleri | `pages/admin/jira-tasks.php` | İş listesi ve durumları |
| Değerlendirme | `pages/admin/evaluations.php` | Dönem, kriter, puanlama |

### 5.3 Çoklu proje

- Kullanıcı giriş yaptığında ilk üyeliğine göre aktif proje seçilir.
- Üyesi olduğu birden fazla proje varsa **sol menüde proje seçici** görünür; seçim `api/switch-project.php` ile yapılır (üyelik doğrulanır).
- SUPER_ADMIN üye olmasa da **tüm aktif projeler** arasında geçiş yapabilir.
- Her veri kaydı (`daily_notes`, `todos`, `on_call` ...) `project_id` ile izole edilir; bir projenin verisi başka projede görünmez.

### 5.4 Koordinatör ekipleri ve değerlendirmeler

**Koordinatör ekip ekranı — Ekip Yönetimi** (`pages/admin/team.php`):

- Koordinatör, sol menüde **Yönetim → Ekip Yönetimi** ekranını görür (aktif projede COORDINATOR rolü yoksa giremez).
- **Programcı ekleme**: sisteme kayitli `user_type = PROGRAMMER` kullanıcıları ekibine ekler; başka koordinatöre bağlı kullanıcılar listelenmez/alınamaz. Proje üyesi değilse otomatik projeye de MEMBER olarak eklenir.
- **Koordinatör başka koordinatör ekleyemez**: hedef kullanıcı herhangi bir projede (veya global olarak) COORDINATOR ise eklenemez — hem aday listesinde görünmez hem de sunucu tarafında engellenir.
- **SUPER_ADMIN görünürlüğü**: super admin hesapları yalnızca SUPER_ADMIN tarafından görünür; koordinatör dahil diğer tüm roller super admin hesaplarını hiçbir liste/görünümde göremez (merkezi filtre: `getAllUsers()` + Ekip Yönetimi aday/ekip listeleri).
- **Yeni programcı oluşturma**: ad, e-posta, şifre ile yerinden hesap açar (tipi otomatik `PROGRAMMER`, rolü `MEMBER`); kullanıcı otomatik ekibe ve projeye eklenir.
- Ekip listesindeki işlemler: **Projeye Ekle** (ekipte olup projede olmayan), **Ekipten Çıkar** (üyelik kalır), **Projeden Çıkar** (hem üyelik hem ekip bağlantısı silinir).
- Tüm işlemler sunucu tarafında doğrulanır: koordinatör yalnızca kendi ekibindeki kullanıcıları çıkarabilir, ekip dışı kullanıcı ekleyemez.
- `pages/admin/projects.php` (Proje Yönetimi) artık **yalnızca SUPER_ADMIN**; koordinatör girmeye çalışırsa Ekip Yönetimi'ne yönlendirilir. SUPER_ADMIN üye tablosundaki **Ekip** sütunundaki açılır menüyle her üyeyi bir koordinatöre bağlayabilir.

**Değerlendirme ekranları**:

- Koordinatör değerlendirme ekranında **yalnızca kendi ekibini** görür; ekip dışı personeli puanlayamaz, göremez (API seviyesinde de engelli).
- **Dönem yönetimi** (ekleme/silme): SUPER_ADMIN, PROJE YÖNETİCİSİ ve KOORDINATOR yapabilir.
- **Kriter yönetimi** (ekleme/silme): SUPER_ADMIN, PROJE YÖNETİCİSİ ve KOORDINATOR yapabilir.
- **Kriterler proje özeldir**: her projenin kendi kriter listesi vardır (`evaluation_criteria.project_id`); proje yöneticisi kendi projesinin kriterlerini belirler.

**Merkezi kapsam (tüm ekranlar)**: `getAllUsers()` (includes/db.php) koordinatör için otomatik olarak yalnızca kendi ekibini + kendini döndürür. Böylece daily notlar, katılım, durum, todo, on-call, raporlar ve eksik-not API'si dahil **tüm ekranlarda** koordinatör yalnızca ekibini görür. Ayrıca `getAllUsers()` SUPER_ADMIN olmayan görüntüleyiciler için `global_role = SUPER_ADMIN` hesaplarını listeden çıkarır — super admin hesaplarını yalnızca super admin görür. Ek olarak `daily_notes`/`daily_statuses` sorguları projeden çıkarılmış kullanıcıların eski kayıtlarını da filtreler.

## 6. CLI Scriptleri

Tüm CLI scriptleri web'den erişilemez; yalnızca komut satırından çalışır (`php_sapi_name() !== 'cli'` kontrolü vardır).

### 6.1 `migrate_run.php` — Güvenli migration

```bash
php migrate_run.php [--data-dir=/yol] [--project=slug] [--dry-run] [--truncate --yes] [--skip-db-backup]
```

| Seçenek | Açıklama |
|---|---|
| `--data-dir=/yol` | JSON kaynak klasörü (varsayılan `./data/`) |
| `--project=slug` | Hedef proje slug'ı (varsayılan `kovusturma`) |
| `--dry-run` | Sadece ön kontrol; hiçbir şey değiştirmez, yedek almaz |
| `--truncate` | Aktarım öncesi tabloları boşaltır (`--yes` zorunlu) |
| `--yes`, `-y` | `--truncate` onayı |
| `--skip-db-backup` | `pg_dump` yedeğini atlar (önerilmez) |

Aşamalar: (1) DB bağlantısı + tablo kontrolü, (2) JSON dosya bütünlüğü, (3) JSON yedeği, (4) `pg_dump` yedeği, (5) veri aktarımı, (6) doğrulama (JSON vs DB sayıları), (7) özet. Ayrıntılar: [`MIGRATION.md`](MIGRATION.md).

### 6.2 `add_user_cli.php` — Konsoldan kullanıcı ekleme

İnteraktif konsol scripti; bilgileri sırayla sorar.

```bash
php add_user_cli.php
```

Menü:

```
1) Yeni kullanıcı ekle
2) Mevcut kullanıcıyı projeye ekle / rol ata
3) Projeyi ve üye sayısını göster
4) Çıkış
```

**Yeni kullanıcı ekleme** akışı: Ad Soyad → E-posta (tekrar kontrol edilir) → Şifre (gizli giriş, iki kez, min 6 karakter) → Rol → (SUPER_ADMIN dışındaysa) Proje seçimi → özet + onay.

- **Tüm roller eklenebilir**: SUPER_ADMIN, PROJECT_MANAGER, COORDINATOR, MEMBER, VIEWER.
- Şifleme `password_hash` (bcrypt, cost 12) ile yapılır.
- Rol MEMBER/VIEWER/COORDINATOR/PROJECT_MANAGER ise kullanıcı seçilen projeye üye olarak eklenir; SUPER_ADMIN ise üye yapılmaz.
- **Seçenek 2** ile mevcut bir kullanıcı başka bir projeye eklenebilir veya rolü güncellenebilir (mevcut üyelik varsa `UPDATE`, yoksa `INSERT`).

Çıktı örneği:

```
=== dailyTakip - Kullanıcı Ekleme (CLI) ===

Ne yapmak istiyorsunuz?
  1) Yeni kullanıcı ekle
  2) Mevcut kullanıcıyı projeye ekle / rol ata
  3) Projeyi ve üye sayısını göster
  4) Çıkış
Secim (1-4) [1]: 1
Ad Soyad: Ayşe Yılmaz
E-posta: ayse@ornek.com
Sifre (gizli giris):
Sifre (tekrar):
Rol
  1) Super Admin (idari - proje yönetimi + kullanıcı yönetimi)
  2) Proje Yöneticisi
  3) Koordinatör
  4) Kullanıcı
  5) Salt Okunur
Secim (1-5) [4]: 4
Hangi projeye eklensin?
  1) Kovuşturma (kovusturma)
Secim (1-1) [1]: 1

--- Özet ---
  Ad     : Ayşe Yılmaz
  E-posta: ayse@ornek.com
  Rol    : Kullanıcı
  Proje  : Kovuşturma (kovusturma)
Onaylıyor musunuz? (e/h) [e]: e

✓ Kullanıcı oluşturuldu: Ayşe Yılmaz (id=cm...)
  Proje üyeliği eklendi (rol: MEMBER)
```

> **Not:** İlk SUPER_ADMIN hesabını bu scriptle oluşturabilirsiniz. DB'nin `pgsql` backend'ine bağlı olduğundan sunucuda (veya DB erişimi olan makinede) çalıştırın.

### 6.3 `status.php` — Sistem durum raporu

Hangi backend'in aktif olduğunu ve veri sayılarını gösterir:

```bash
php status.php
```

Çıktı:

- Backend (PostgreSQL / JSON) + bağlantı bilgisi
- Tablo bazında kayıt sayıları (users, daily_notes, todos ...)
- Aktif projeler
- JSON dosyalarının son yazılma zamanı (migration sonrası **değişmemiş** olmalı)

**Doğrulama yöntemi:** `php status.php` → web'den bir not ekle → tekrar `php status.php`. JSON dosyası zamanı sabit kalmalı, ilgili tablo sayısı artmalıdır.

### 6.4 `superAdminReset.php` — SUPER_ADMIN hesabını garanti et / şifre sıfırla

SUPER_ADMIN hesabı yoksa oluşturur, varsa şifresini varsayılan `Ankara123` yapar ve hesabı aktifleştirir.

```bash
# Varsayılan: superadmin@gelirler.gov.tr / Ankara123
php superAdminReset.php

# Sadece kontrol (hiçbir şey yazmaz)
php superAdminReset.php --dry-run

# Farklı e-posta / ad / şifre
php superAdminReset.php --email=admin@ornek.com --name="Sistem Yöneticisi" --password=YeniSifre123
```

| Seçenek | Açıklama |
|---|---|
| `--email=...` | SUPER_ADMIN e-postası (varsayılan `superadmin@gelirler.gov.tr`) |
| `--name=...` | Yeni hesap oluşturulacaksa ad (varsayılan `Super Admin`) |
| `--password=...` | Yeni şifre (varsayılan `Ankara123`, en az 6 karakter) |
| `--dry-run` | Değişiklik yazmaz, yalnızca raporlar |

- Birden fazla SUPER_ADMIN varsa **hepsinin** şifresini sıfırlar.
- Belirtilen e-posta başka rolde kayıtlıysa o hesap SUPER_ADMIN yapılır.
- Tüm işlem tek transaction içindedir.

### 6.5 Super Admin'e geçici yükseltme (elevation)

`COORDINATOR` ve `PROJECT_MANAGER` rolleri, super admin e-posta + şifresini girerek oturumlarını geçici olarak `SUPER_ADMIN` yetkisine yükseltebilir. Rol veritabanında **değişmez**; yalnızca oturum (session) bazlıdır.

**Kullanım:**
1. Koordinatör/PM olarak giriş yapın.
2. Sol menüdeki **🔐 Super Admin Girişi** butonuna (veya Profil sayfasındaki forma) tıklayın.
3. Super admin e-posta ve şifresini girin.
4. Yükseltme sonrası üstte mor **"Super Admin modundasınız"** banner'ı görünür.
5. **"Kendi hesabıma dön"** ile koordinatör/PM oturumunuza geri dönersiniz.

**Güvenlik:**
- Yalnızca `COORDINATOR` ve `PROJECT_MANAGER` rolleri yükseltebilir.
- Impersonation aktifken yükseltme kapalıdır.
- Session bazlı hız sınırı: 10 dakika içinde en fazla 5 hatalı deneme.
- CSRF koruması + POST zorunludur; başarılı yükseltme ve geri dönüşte `session_regenerate_id(true)` çalışır.
- Tüm yükseltme/geri dönüş olayları `error_log`'a yazılır; **şifre asla loglanmaz**.
- Yükseltilmiş oturumda başlatılan impersonation, geri dönüşte otomatik temizlenir.

> ⚠️ Super admin şifresi paylaşıldığı için bu özellik yalnızca güvenilir koordinatör/PM'lere açılmalıdır. Şüpheli durumda `superAdminReset.php` ile şifreyi değiştirin.

### 6.6 `sync_sybase_holidays.php` — Sybase'den tatil senkronizasyonu

Sybase ASE üzerindeki `EVDO..PTATILGUNLERI` ve `EVDO..PYARIM_CALISMA_GUNLERI` tablolarından tatilleri çekip PostgreSQL `holidays` tablosuna yazar.

```bash
# Önce dry-run (hiçbir şey yazmaz)
SYBASE_PASS='***' php sync_sybase_holidays.php --dry-run

# Gerçek senkronizasyon (bu yılın başından itibaren)
SYBASE_PASS='***' php sync_sybase_holidays.php

# Belirli tarihten itibaren / belirli proje
SYBASE_PASS='***' php sync_sybase_holidays.php --from=2026-01-01 --project=1
```

| Ortam değişkeni | Varsayılan | Açıklama |
|---|---|---|
| `SYBASE_HOST` | `10.251.65.134` | Sybase sunucusu |
| `SYBASE_PORT` | `4300` | Sybase portu |
| `SYBASE_USER` | `sa` | Kullanıcı |
| `SYBASE_PASS` | — | **Zorunlu**; koda/git'e yazılmaz |
| `SYBASE_DB` | `EVDO` | Veritabanı |

- `PTATILGUNLERI`: `ILKTATILGUNU`–`SONTATILGUNU` aralığı günlere açılır, tam gün olarak yazılır.
- `PYARIM_CALISMA_GUNLERI`: her tarih yarım gün olarak yazılır; aynı tarih tam gün ise tam gün önceliklidir.
- Mevcut kayıtlar ad/yarım gün farkı varsa güncellenir, aynıysa atlanır.
- `pdo_dblib` (FreeTDS) gerektirir; sunucuda kurulu olmalıdır.

## 7. Sorun Giderme

| Belirti | Sebep | Çözüm |
|---|---|---|
| `could not find driver` (web'de) | Apache PHP'sinde `pdo_pgsql` yok | [4.4](#44-apache--php-ayarları) — web ve CLI PHP'nin eklentisi aynı olmalı |
| `could not find driver` (CLI'da) | CLI PHP farklı kurulum | `php -r 'var_dump(extension_loaded("pdo_pgsql"));'` → eksikse ilgili paket |
| `invalid input syntax for type boolean: ""` | Boş string boolean sütuna bind edildi | İlgili fonksiyonda `$var ? 1 : 0` dönüşümü |
| Foreign key ihlali (`on_call_user_id_fkey`) | JSON'da silinmiş kullanıcıya referans | Migration atlar; elle temizleyin veya `add_user_cli.php` ile kullanıcı ekleyin |
| Sayfa 404 ama dosya var | Mount/sync gecikmesi veya Apache DocumentRoot farklı | Sunucuda `ls -la <dosya>`; `httpd -S` ile vhost kontrolü |
| `config.php` düz metin servis ediliyor | Başındaki `<?php` etiketi kaybolmuş | Etiketi geri koyun + parolayı değiştirin |
| Sayfa proje yönetimine yönlendiriyor | Kullanıcı SUPER_ADMIN ve başka sayfada | SUPER_ADMIN yalnızca Proje/Kullanıcı Yönetimi + Profil görür |

## 8. Güvenlik Notları

- **`config.php` DB parolası içerir.** Web kökünde olduğu için `.htaccess` (`Require all denied`) ile korunmalıdır; erişilebilirliğini düzenli kontrol edin.
- Tüm formlar **CSRF token** ile korunur; API uçları `verifyCsrfToken()` kontrolü yapar.
- Şifreler `password_hash()` (bcrypt, cost 12) ile saklanır; düz metin yoktur.
- Oturum süresi `SESSION_LIFETIME` (varsayılan 30 gün) ile sınırlıdır; `auth.php`'de ayrıca 1 günlük hareketsizlik kontrolü vardır.
- Parola değişikliği yapıldıysa eski parola hiçbir yerde (log, yedek metni) tutulmamalıdır.

## 9. Dosya Yapısı

```
dailyTakip/
├── index.php                  # Dashboard
├── login.php                  # Giriş
├── config.php                 # Yapılandırma (DB, roller, limitler)
├── schema_v2.sql              # PostgreSQL şeması
├── db_init.sh                 # DB + kullanıcı + tablo oluşturma
├── migrate_run.php            # Güvenli migration runner (CLI)
├── migrate_to_postgres.php    # Migration adımları (migrate_run.php çağırır)
├── add_user_cli.php           # Konsoldan kullanıcı ekleme (CLI)
├── status.php                 # Durum raporu (CLI)
├── backups/                   # Migration yedekleri (JSON + pg_dump)
├── data/                      # v1 JSON verileri (salt okunur yedek)
├── includes/
│   ├── config.php             # Root config'i include eder
│   ├── auth.php               # Oturum, roller, requireSuperAdmin() vb.
│   ├── functions.php          # Yardımcı fonksiyonlar (flash, escapeHtml ...)
│   ├── models.php             # Uygulama model katmanı
│   ├── db.php                 # Backend seçici + PDO adapter (eski imzalar)
│   ├── db_pdo.php             # PDO/PostgreSQL katmanı
│   ├── db_json.php            # Eski JSON backend (geri dönüş)
│   ├── header.php             # Layout: nav, proje seçici, rol bazlı görünürlük
│   └── footer.php
├── api/                       # AJAX uçları (logout, switch-project, impersonate ...)
├── pages/                     # Uygulama ekranları
│   ├── admin/                 # Yönetim ekranları (projects, users, holidays ...)
│   └── ...
└── assets/                    # CSS, JS, ikonlar
```

---

**Sürüm:** 2.0.0 · **PHP:** 7.x/8.x · **Veritabanı:** PostgreSQL 9.2+
