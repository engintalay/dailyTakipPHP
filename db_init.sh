#!/bin/bash
# PostgreSQL Database Init Script for dailyTakip v2
# Bu script veritabanı, kullanıcı ve tabloları oluşturur

set -e

# Configuration - Environment variables veya defaults
DB_NAME="${DB_NAME:-dailytakip}"
DB_USER="${DB_USER:-dailytakip_user}"
DB_PASS="${DB_PASS:-}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"
SCHEMA_FILE="${SCHEMA_FILE:-schema_v2.sql}"
PROJECT_NAME="${PROJECT_NAME:-Kovuşturma}"
PROJECT_SLUG="${PROJECT_SLUG:-kovusturma}"

echo "================================================"
echo "  dailyTakip v2 - PostgreSQL Database Init"
echo "================================================"
echo ""

# Check if running as root or with sudo
if [ "$(id -u)" -ne 0 ]; then
    echo "WARNING: Bu script root veya sudo ile çalıştırılmalı!"
    echo "         Kullanım: sudo ./db_init.sh"
    echo ""
fi

# Get password if not provided via environment
if [ -z "$DB_PASS" ]; then
    echo "Kullanıcı şifresini girin (veya Enter ile rastgele şifre):"
    read -s DB_PASS
    
    if [ -z "$DB_PASS" ]; then
        # Rastgele şifre oluştur
        DB_PASS=$(openssl rand -base64 12 | tr -d /=+ | cut -c1-16)
        echo ""
        echo "Rastgele şifre oluşturuldu: $DB_PASS"
    fi
    echo ""
fi

# Check if PostgreSQL is running (pg_isready yerine basit bağlantı testi)
echo "[1/6] PostgreSQL servis durumu kontrol ediliyor..."
sudo -u postgres psql -h "$DB_HOST" -p "$DB_PORT" -c "SELECT version();" > /dev/null 2>&1
if [ $? -ne 0 ]; then
    echo "  ERROR: PostgreSQL'e bağlanılamıyor!"
    echo "  Kontrol edin:"
    echo "    - PostgreSQL servisi çalışıyor mu? (sudo systemctl status postgresql)"
    echo "    - pg_hba.conf dosyasında izinler doğru mu?"
    echo "    - Port $DB_PORT açık mı?"
    exit 1
fi
echo "  ✓ PostgreSQL çalışıyor"
echo ""

# Check if schema file exists
if [ ! -f "$SCHEMA_FILE" ]; then
    echo "  ERROR: Şema dosyası bulunamadı: $SCHEMA_FILE"
    exit 1
fi
echo "  ✓ Şema dosyası bulundu: $SCHEMA_FILE"
echo ""

# Check if database exists
echo "[2/6] Veritabanı kontrol ediliyor: '$DB_NAME'..."
DB_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" 2>/dev/null || echo "0")
if [ "$DB_EXISTS" = "1" ]; then
    echo "  ! Veritabanı '$DB_NAME' zaten mevcut!"
    echo "  ! Var olan veriler korunacak."
else
    echo "  ✓ Veritabanı oluşturuluyor: '$DB_NAME'..."
    sudo -u postgres createdb "$DB_NAME"
    echo "  ✓ Veritabanı oluşturuldu"
fi
echo ""

# Check if user exists
echo "[3/6] Kullanıcı kontrol ediliyor: '$DB_USER'..."
USER_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$DB_USER'" 2>/dev/null || echo "0")
if [ "$USER_EXISTS" = "1" ]; then
    echo "  ✓ Kullanıcı '$DB_USER' zaten mevcut"
    echo "  ✓ Şifre güncelleniyor..."
    # Non-interactive şifre güncelleme
    sudo -u postgres psql -d "$DB_NAME" -c "ALTER USER $DB_USER WITH PASSWORD '$DB_PASS';"
    echo "  ✓ Şifre güncellendi"
    echo "  ✓ İzinler kontrol ediliyor..."
    sudo -u postgres psql -d "$DB_NAME" -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;" 2>/dev/null || true
    sudo -u postgres psql -d "$DB_NAME" -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO $DB_USER;" 2>/dev/null || true
    sudo -u postgres psql -d "$DB_NAME" -c "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO $DB_USER;" 2>/dev/null || true
    sudo -u postgres psql -d "$DB_NAME" -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO $DB_USER;" 2>/dev/null || true
    sudo -u postgres psql -d "$DB_NAME" -c "ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO $DB_USER;" 2>/dev/null || true
    echo "  ✓ İzinler güncellendi"
else
    echo "  ✓ Kullanıcı oluşturuluyor: '$DB_USER'..."
    # Non-interactive kullanıcı oluşturma
    sudo -u postgres psql -d "$DB_NAME" -c "CREATE USER $DB_USER WITH PASSWORD '$DB_PASS';"
    echo "  ✓ Kullanıcı oluşturuldu"
fi
echo ""

# Set database ownership
echo "[4/6] Veritabanı sahipliği ayarlanıyor..."
sudo -u postgres psql -d "$DB_NAME" -c "ALTER DATABASE $DB_NAME OWNER TO $DB_USER;"
echo "  ✓ Sahiplik '$DB_USER' olarak ayarlandı"
echo ""

# Run schema script
echo "[5/6] Tablolar oluşturuluyor..."
echo "  ✓ Şema dosyası çalıştırılıyor: $SCHEMA_FILE..."
sudo -u postgres psql -d "$DB_NAME" -f "$SCHEMA_FILE" > /tmp/db_init_output.log 2>&1

if [ $? -ne 0 ]; then
    echo "  ERROR: Tablo oluşturma başarısız!"
    echo "  Detaylar: /tmp/db_init_output.log"
    cat /tmp/db_init_output.log
    exit 1
fi
echo "  ✓ Tablolar oluşturuldu"
echo ""

# Set table ownership to DB_USER
echo "[6/6] Tablo sahipliği '$DB_USER' olarak ayarlanıyor..."
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE projects OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE users OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE project_members OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE coordinator_manager OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE daily_notes OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE daily_statuses OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE attendances OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE todos OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE on_call OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE on_call_team OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE holidays OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE jira_tasks OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE evaluation_periods OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE evaluation_criteria OWNER TO $DB_USER;"
sudo -u postgres psql -d "$DB_NAME" -c "ALTER TABLE evaluations OWNER TO $DB_USER;"
echo "  ✓ Tablo sahipliği güncellendi"
echo ""

# Create default project
echo "[7/7] Varsayılan proje oluşturuluyor: '$PROJECT_NAME'..."
PROJECT_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM projects WHERE slug='$PROJECT_SLUG'" "$DB_NAME" 2>/dev/null || echo "0")
if [ "$PROJECT_EXISTS" != "1" ]; then
    sudo -u postgres psql -d "$DB_NAME" -c "INSERT INTO projects (name, slug, is_active) VALUES ('$PROJECT_NAME', '$PROJECT_SLUG', true);"
    echo "  ✓ Proje oluşturuldu: $PROJECT_NAME (slug: $PROJECT_SLUG)"
else
    echo "  ! Proje zaten mevcut: $PROJECT_NAME"
fi
echo ""

# Verify connection
echo "================================================"
echo "  Bağlantı Testi"
echo "================================================"
PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -c "\dt" > /tmp/db_tables.log 2>&1

if [ $? -ne 0 ]; then
    echo "  WARNING: Bağlantı testinde hata!"
    cat /tmp/db_tables.log
else
    echo "  ✓ Bağlantı başarılı!"
    echo ""
    echo "  Oluşturulan tablolar:"
    cat /tmp/db_tables.log | grep -E "^(daily|projects|users|project|coordinator|todos|on_call|holidays|jira|evaluation)" | head -20
fi
echo ""

# Success message
echo "================================================"
echo "  ✓ Veritabanı hazırlığı tamamlandı!"
echo "================================================"
echo ""
echo "Sonraki adımlar:"
echo ""
echo "1. config.php dosyasını PostgreSQL için güncelle:"
echo "   define('DB_TYPE', 'pgsql');"
echo "   define('DB_HOST', '$DB_HOST');"
echo "   define('DB_PORT', '$DB_PORT');"
echo "   define('DB_NAME', '$DB_NAME');"
echo "   define('DB_USER', '$DB_USER');"
echo "   define('DB_PASS', '$DB_PASS');"
echo ""
echo "2. includes/db.php dosyasını güncelle (PDO wrapper kullan):"
echo "   // Eski JSON fonksiyonlarını yedekle"
echo "   // include 'includes/db.php';"
echo "   // Yeni PDO wrapper'ı ekle"
echo "   include 'includes/db_pdo.php';"
echo "   db_pdo_init();"
echo ""
echo "3. Migration scripti ile mevcut JSON verilerini aktar:"
echo "   php migrate_to_postgres.php"
echo ""
echo "================================================"
echo ""
echo "Not: Şifreyi güvenli bir yere kaydedin."
echo "     DB_PASS environment variable'ı ile gelecek sefer otomatik kullanılabilir."
echo ""

# Cleanup
rm -f /tmp/db_init_output.log /tmp/db_tables.log
