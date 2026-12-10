#!/bin/bash
# ============================================================
# dailyTakip - PostgreSQL giris hatasi teshis scripti
#
# "password authentication failed" hatasinin sebebini toplar.
# Sadece OKUR, hicbir sey degistirmez.
#
# Kullanim (postgres sunucusunun oldugu makinede):
#   ./diag_pg.sh
#   ./diag_pg.sh FARKLI_SIFRE        # varsayilan config.php'deki sifredir
#
# Ciktiyi aynen yapistirip gonderin.
# ============================================================

DB_NAME="${DB_NAME:-dailytakip}"
DB_USER="${DB_USER:-dailytakip_user}"
DB_PASS="${1:-${DB_PASS:-2nYrLFSwkzS6KY3A}}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"

PSQL="sudo -u postgres psql -tAX"

echo "======================================================"
echo " [1] Sunucu bilgisi (sudo -u postgres'in eristigi kume)"
echo "======================================================"
$PSQL -c "SELECT 'version=' || current_setting('server_version')
       || ' | port=' || current_setting('port')
       || ' | pw_enc=' || current_setting('password_encryption')
       || ' | hba=' || current_setting('hba_file');" 2>&1

echo ""
echo "======================================================"
echo " [2] 5432 portunu gercekten kim dinliyor?"
echo "======================================================"
(ss -ltnp 2>/dev/null || netstat -ltnp 2>/dev/null) | grep -E ":$DB_PORT\b" || echo "  !! $DB_PORT portunda dinleyen yok"

echo ""
echo "======================================================"
echo " [3] Rol ve sifre hash turu"
echo "======================================================"
ROW=$($PSQL -c "SELECT 'login=' || rolcanlogin
             || ' | hash=' || CASE
                  WHEN rolpassword LIKE 'SCRAM%' THEN 'SCRAM'
                  WHEN rolpassword LIKE 'md5%'   THEN 'md5'
                  WHEN rolpassword IS NULL       THEN 'SIFRE-YOK'
                  ELSE 'DIGER' END
             || ' | created=' || COALESCE(rolcreationtime::text,'-')
        FROM pg_roles WHERE rolname = '$DB_USER';" 2>&1)
if [ -z "$ROW" ]; then
    echo "  !! ROL BULUNAMADI: '$DB_USER' bu kumede yok (farkli kume/port mu?)"
else
    echo "  $ROW"
fi
DBEXISTS=$($PSQL -c "SELECT datname FROM pg_database WHERE datname='$DB_NAME';" 2>&1)
if [ -z "$DBEXISTS" ]; then
    echo "  !! VERITABANI BULUNAMADI: '$DB_NAME' bu kumede yok"
else
    echo "  veritabani '$DB_NAME': var"
fi

echo ""
echo "======================================================"
echo " [4] pg_hba.conf - etkin satirlar (sira = oncelik)"
echo "======================================================"
HBA=$(sudo -u postgres psql -tAc "SHOW hba_file;" 2>/dev/null)
if [ -n "$HBA" ]; then
    sudo grep -nEv '^[[:space:]]*(#|$)' "$HBA" 2>/dev/null || echo "  (dosya okunamadi: $HBA)"
else
    echo "  (hba_file bulunamadi)"
fi

echo ""
echo "======================================================"
echo " [5] TCP baglanti testi ($DB_USER@$DB_HOST:$DB_PORT/$DB_NAME)"
echo "======================================================"
OUT=$(PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -c "SELECT 1;" 2>&1)
if [ $? -eq 0 ]; then
    echo "  OK - TCP baglantisi calisiyor"
else
    echo "  FAIL - $OUT"
fi

echo ""
echo "======================================================"
echo " [6] Son PostgreSQL loglari (giris reddinin sebebi)"
echo "======================================================"
journalctl -u postgresql --since "15 min ago" --no-pager 2>/dev/null | tail -12
LOGDIR=$(ls -d /var/log/postgresql 2>/dev/null)
if [ -n "$LOGDIR" ]; then
    sudo tail -n 12 "$LOGDIR"/*.log 2>/dev/null
fi
LOGDIR2=$(ls -d /var/lib/pgsql/data/log /var/lib/pgsql/*/data/log 2>/dev/null | head -1)
if [ -n "$LOGDIR2" ]; then
    sudo tail -n 12 "$LOGDIR2"/*.log 2>/dev/null
fi
echo "  (yukarida bos ise log kapali olabilir: log_destination ayarina bakin)"

echo ""
echo "======================================================"
echo " TESHIS KURALLARI"
echo "======================================================"
echo " - [3] hash=SCRAM ise ve md5 kullaniyorsaniz:"
echo "     sudo -u postgres psql -c \"SET password_encryption='md5'; ALTER ROLE $DB_USER WITH LOGIN PASSWORD '...';\""
echo " - [4] 'host ... 127.0.0.1/32 scram-sha-256' satiri,"
echo "     $DB_USER md5 satirindan ONCE geliyorsa md5 satirini usteye tasiyin"
echo " - [3] ROL/DB bulunamadi ise: [2]deki farkli kumeye baglanip orada olusturun"
echo "======================================================"
