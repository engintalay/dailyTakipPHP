# JSON → PostgreSQL Migration Kılavuzu

Bu doküman, eski dailyTakip (v1) kurulumundaki JSON dosyalarının yeni
PostgreSQL tabanlı dailyTakip v2 veritabanına aktarılmasını anlatır.

- Kaynak: eski sunucudaki `data/` klasörü (11 JSON dosyası)
- Hedef: `config.php` içinde tanımlı PostgreSQL veritabanı
- Araçlar: `migrate_run.php` (güvenli çalıştırıcı) + `migrate_to_postgres.php` (aktarım)

---

## 1. Ön Koşullar

| Gereksinim | Kontrol |
|---|---|
| PHP 7.0+ ve `pdo_pgsql` | `php -m \| grep pgsql` |
| PostgreSQL erişimi | `config.php` içindeki `DB_*` sabitleri |
| Şema kurulu | `sudo ./db_init.sh` veya restore edilmiş dump |
| Hedef proje | `projects` tablosunda `kovusturma` slug'ı |
| JSON kaynağı | Eski sunucudan kopyalanmış `data/` klasörü |

> **Not:** `migrate_run.php` yalnızca CLI'dan çalışır. Web sunucusundan
> erişilemez.

---

## 2. JSON Klasörünü Kopyalama

Eski sunucudaki `data/` klasörünü yeni sunucuya kopyalayın. Örnek:

```bash
# Eski sunucudan
scp -r user@eski-sunucu:/path/dailyTakip/data /tmp/dailytakip-data

# Yeni sunucuda migration
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --dry-run
```

`--data-dir` verilmezse script kendi yanındaki `./data/` klasörünü kullanır.

Beklenen dosyalar:

```
users.json
daily_notes.json
daily_statuses.json
attendances.json
todos.json
on_call.json
holidays.json
jira_tasks.json
evaluation_periods.json
evaluation_criteria.json
evaluations.json
```

---

## 3. Çalıştırma

### 3.1 Kuru çalıştırma (önerilir)

Hiçbir şey yazmaz; yalnızca ortamı, JSON bütünlüğünü ve hedef projeyi kontrol eder.

```bash
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --dry-run
```

Çıktıda şunları doğrulayın:

- `pdo_pgsql` yüklü
- DB bağlantısı başarılı
- 14 tablo mevcut
- Tablo sahipliği `dailytakip_user` (veya `DB_USER`)
- Proje bulundu: `kovusturma (id=...)`
- Her JSON dosyası için kayıt sayısı

### 3.2 Boş veritabanına tam aktarım

Hedef DB boşaltılacaksa `--truncate --yes` ile tek komutta sıfırlayıp aktarabilirsiniz:

```bash
php migrate_run.php \
  --data-dir=/tmp/dailytakip-data \
  --project=kovusturma \
  --truncate --yes
```

`--truncate` şu tabloları `RESTART IDENTITY CASCADE` ile boşaltır
(`projects` hariç):

```
evaluations, evaluation_criteria, evaluation_periods,
jira_tasks, holidays, on_call, on_call_team,
todos, attendances, daily_statuses, daily_notes,
project_members, users
```

> `--truncate` olmadan çalıştırırsanız migration **idempotent**tir:
> mevcut kayıtlar atlanır, yalnızca eksikler eklenir.

### 3.3 Mevcut veriyi koruyarak ekleme

```bash
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma
```

---

## 4. Seçenekler

| Seçenek | Açıklama |
|---|---|
| `--data-dir=/yol` | JSON kaynak klasörü (varsayılan `./data/`) |
| `--project=slug` | Hedef proje slug'ı (varsayılan `kovusturma`) |
| `--dry-run` | Sadece kontrol; yazma ve yedek yok |
| `--truncate` | Aktarım öncesi tabloları boşaltır (`--yes` zorunlu) |
| `--yes`, `-y` | `--truncate` onayı |
| `--skip-db-backup` | `pg_dump` yedeğini atlar (önerilmez) |

---

## 5. Aktarılan Veriler ve Dönüşümler

| JSON | Tablo | Dönüşüm |
|---|---|---|
| `users.json` | `users` | `ADMIN→COORDINATOR`, `MEMBER→MEMBER`, `VIEWER→VIEWER`; `is_active` ve `created_at` korunur; `user_type=PROGRAMMER` |
| — | `project_members` | Her kullanıcı projeye üye olarak eklenir |
| `daily_notes.json` | `daily_notes` | `id`, `created_at` korunur; `tags` dizi ise `, ` ile birleştirilir; `files` string tutulur |
| `daily_statuses.json` | `daily_statuses` | `id`, `created_at` korunur; `type` aynen (`OFFICE/REMOTE/LEAVE/SICK`) |
| `attendances.json` | `attendances` | `id`, `created_at` korunur; `present` 1/0 → boolean |
| `todos.json` | `todos` | `id`, `created_at`, `updated_at`, `completed_at` korunur; `DONE→COMPLETED`; `parent_id` ikinci geçişte bağlanır |
| `on_call.json` | `on_call_team`, `on_call` | `team` listesi + `assignments`; geçersiz kullanıcılar atlanır |
| `holidays.json` | `holidays` | `is_half_day=false` (eski JSON'da alan yok) |
| `jira_tasks.json` | `jira_tasks` | `id`, `created_at` korunur; `PENDING` aynen |
| `evaluation_periods.json` | `evaluation_periods` | `id`, `created_at` korunur |
| `evaluation_criteria.json` | `evaluation_criteria` | `id`, `created_at` korunur |
| `evaluations.json` | `evaluations` | `id`, `evaluated_at`, `created_at` korunur; `scores` JSON string |

### Kritik teknik notlar

- **Aktif proje:** `db_pdo_*` yardımcıları projeyi `$_SESSION['project_id']`
  üzerinden okur. CLI'da session boş olduğu için migration script'i bu değeri
  açıkça set eder. Aksi halde tüm proje bazlı kayıtlar `project_id=1`'e yazılır.
- **Boolean:** PDO `false` değerini `""` olarak gönderir; PostgreSQL bunu
  reddeder (`22P02`). Bu yüzden `present` ve `is_half_day` alanları `0/1`
  integer olarak yazılır.
- **Transaction:** Tüm aktarım tek transaction içindedir. Herhangi bir hata
  olursa `rollBack` yapılır ve hiçbir veri yazılmaz.

---

## 6. Yedekleme

`--dry-run` hariç her çalıştırmada `backups/<YYYYmmdd_HHMMSS>/` altına:

1. JSON dosyalarının kopyası
2. `pg_dump` çıktısı (`db_dailytakip.sql`)

yazılır. `pg_dump` başarısız olursa migration durur
(`--skip-db-backup` ile atlanabilir, önerilmez).

---

## 7. Doğrulama

Script sonunda otomatik doğrulama yapar:

- ID korunan tablolarda her JSON ID'sinin DB'de bulunduğunu kontrol eder
- Proje bazlı tablolarda JSON ve DB kayıt sayılarını karşılaştırır

Manuel kontrol örnekleri:

```sql
-- Kullanıcı sayısı ve pasifler
SELECT COUNT(*) AS toplam, COUNT(*) FILTER (WHERE NOT is_active) AS pasif FROM users;

-- Tablo bazlı sayımlar
SELECT 'daily_notes' AS tablo, COUNT(*) FROM daily_notes WHERE project_id = 1
UNION ALL SELECT 'daily_statuses', COUNT(*) FROM daily_statuses WHERE project_id = 1
UNION ALL SELECT 'attendances', COUNT(*) FROM attendances WHERE project_id = 1
UNION ALL SELECT 'todos', COUNT(*) FROM todos WHERE project_id = 1
UNION ALL SELECT 'on_call', COUNT(*) FROM on_call WHERE project_id = 1
UNION ALL SELECT 'holidays', COUNT(*) FROM holidays WHERE project_id = 1
UNION ALL SELECT 'jira_tasks', COUNT(*) FROM jira_tasks WHERE project_id = 1
UNION ALL SELECT 'evaluations', COUNT(*) FROM evaluations WHERE project_id = 1;

-- Zaman damgası korundu mu?
SELECT id, created_at FROM daily_notes ORDER BY created_at LIMIT 5;
```

Beklenen referans sayılar (63.185 verisi):

| Tablo | Kayıt |
|---|---|
| users | 13 (2 pasif) |
| daily_notes | 996 |
| daily_statuses | 1357 |
| attendances | 1042 |
| todos | 30 |
| on_call | 128 |
| holidays | 7 |
| jira_tasks | 6 |
| evaluation_periods | 4 |
| evaluation_criteria | 7 |
| evaluations | 23 |

---

## 8. Geri Alma

Migration başarısız olursa transaction otomatik geri alınır. Yine de manuel
geri dönüş gerekirse:

```bash
# JSON yedeği
cp backups/<tarih>/*.json data/

# DB yedeği
PGPASSWORD='...' psql -h 127.0.0.1 -U dailytakip_user -d dailytakip \
  -f backups/<tarih>/db_dailytakip.sql
```

---

## 9. Sorun Giderme

| Hata | Neden / Çözüm |
|---|---|
| `pdo_pgsql yuklu degil` | `sudo apt install php-pgsql` (sunucu yöneticisi) |
| `Baglanti kurulamadi` | `config.php` `DB_*` değerleri, `pg_hba.conf`, şifre |
| `Eksik tablolar` | `sudo ./db_init.sh` veya dump restore |
| `Sahibi ... olmayan tablolar` | `ALTER TABLE ... OWNER TO dailytakip_user` |
| `'kovusturma' slug'li proje yok` | `db_init.sh` projeyi oluşturur; veya `--project=` ile doğru slug verin |
| `invalid input syntax for type boolean: ""` | Eski sürüm; güncel script `0/1` gönderir |
| `duplicate key value violates unique constraint` | `--truncate --yes` ile temiz aktarım yapın |
| `JSON klasoru bulunamadi` | `--data-dir` yolunu kontrol edin |

---

## 10. Hızlı Referans

```bash
# 1) Kuru çalıştırma
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --dry-run

# 2) Boş DB'ye tam aktarım
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --truncate --yes

# 3) Doğrulama
php migrate_run.php --data-dir=/tmp/dailytakip-data --project=kovusturma --dry-run
```
