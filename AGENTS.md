## Project: dailyTakip v2 — PostgreSQL & Multi-Project

### PHP Version Notes
- **Current**: PHP 7.3.33
- **v2 Requirements**: PHP 7.x/8.x (PDO, typed properties available)
- Modern syntax allowed: `??`, `[]`, `array_column()`, `json_encode()` flags
- Backward compatibility maintained via `db_pdo.php` wrapper

### Storage
- **v1**: JSON files in `data/` (no MySQL/SQLite)
- **v2**: PostgreSQL (15 tablo, project isolation)
- Migration: `php migrate_to_postgres.php` ile JSON → PostgreSQL
- PDO wrapper: `includes/db_pdo.php` (mevcut fonksiyon imzaları korunur)

### Database Schema (PostgreSQL 9.2+)
- **projects** — proje bilgileri
- **users** — kullanıcılar + global_role
- **project_members** — kullanıcı-proje-rol ilişkisi
- **coordinator_manager** — koordinatör→manager hiyerarşisi
- **daily_notes, daily_statuses, attendances, todos**
- **on_call, on_call_team, holidays, jira_tasks**
- **evaluation_periods, evaluation_criteria, evaluations**
- Her tablo `project_id` ile izole

### Roles (v2 Hiyerarşisi)
```
SUPER_ADMIN (idari)
    └── PROJECT_MANAGER
            └── COORDINATOR
                    └── MEMBER / VIEWER
```
- `project_members` tablosunda rol belirlenir
- `viewer_scope`: `MANAGER` veya `USER`

### Migration Steps
1. PostgreSQL başlat: `sudo systemctl start postgresql`
2. DB oluştur: `sudo ./db_init.sh`
3. Veri aktar: `php migrate_to_postgres.php`
4. config.php güncelle: `DB_TYPE => 'pgsql'`
5. db.php -> db_pdo.php include

### Auth
- v1: `ADMIN`, `MEMBER`, `VIEWER`
- v2: `SUPER_ADMIN`, `PROJECT_MANAGER`, `COORDINATOR`, `MEMBER`, `VIEWER`
- `project_members.role` ile proje bazlı yetkilendirme
- `canViewManagement()`, `requireManagementAccess()` güncellenecek

### New Files
- `schema_v2.sql` — PostgreSQL şeması
- `db_init.sh` — DB init scripti (interactive password support)
- `db_pdo.php` — PDO wrapper layer (`db_pdo_*` fonksiyonları)
- `includes/db_json.php` — eski JSON backend (DB_TYPE != pgsql)
- `migrate_to_postgres.php` — JSON → PostgreSQL migration

### DB Backend Mimarisi
- `includes/db.php` backend seçici + PDO adapter: eski fonksiyon imzalarını korur
- `DB_TYPE=pgsql` → `db_pdo.php` + adapter; aksi halde `db_json.php`
- `includes/config.php` root `config.php`'yi include eder (tek konfigürasyon)
- Legacy eşlemeler: `ADMIN→COORDINATOR`, todo `DONE↔COMPLETED`,
  jira `ASSIGNED↔IN_PROGRESS` / `DONE↔COMPLETED`
- Aktif proje `$_SESSION['project_id']`; login'de ilk üyelikten seçilir

### How to run checks
- PHP syntax: `php -l <file>`
- DB init: `sudo ./db_init.sh`
- Migration: `php migrate_to_postgres.php`
- PostgreSQL: `sudo -u postgres psql -d dailytakip`

## Development Environment (ÖNEMLİ)

- Geliştirme **farklı bir makinede** yapılır; proje dosyaları SSH ile mount edilmiş klasör üzerinde değiştirilir.
- Bu ortamda uygulama sürümleri (PHP, PostgreSQL vb.) ve sunucu genel ayarları (servisler, paketler, izinler) **doğrudan değiştirilemez**.
- Sürüm/ayar değişikliği gereken durumlarda kullanıcı **bilgilendirilmeli** ve gerekli değişiklik **kullanıcıdan istenmelidir**; aksi halde uygulamanın çalıştığı sunucuda gerekli değişiklikler yapılamaz.
- Kod değişiklikleri dosya sistemi üzerinden yapılabilir; sunucu tarafı işlemler (servis başlatma, paket kurma, DB kullanıcı oluşturma vb.) için kullanıcıya talimat ver.

### Veritabanı erişimi (ÖNEMLİ)

- Proje uzaktan mount edilmiş bir SSH klasörü üzerinde geliştirilir; bu makinede **PostgreSQL/Sybase bağlantısı yoktur**.
- PHP ile veritabanına bağlanan kodlar (`status.php`, migration, `superAdminReset.php`, veri sorguları, Sybase senkron scriptleri) burada **hata verir veya hiç bağlanmaz**.
- Bu ortamda yalnızca `php -l` ile sözdizimi kontrolü yapılabilir. DB'ye bağlanan doğrulamalar **sunucuda** yapılmalıdır.
- DB erişimi gerektiren testler için kullanıcıya sunucuda çalıştırılacak komutlar verilir; sonuç kullanıcıdan alınır.
- SQL/migration çalıştırma talimatları **daima** şu biçimde verilir (bu iş özelinde `sudo -u postgres` kullanılmaz):
  `PGPASSWORD='<DB_PASS>' psql -h 127.0.0.1 -p 5432 -U dailytakip_user -d dailytakip -f guncelleme.sql`
  (`<DB_PASS>` → `config.php` içindeki `DB_PASS`, `guncelleme.sql` → çalıştırılacak SQL dosyası).
