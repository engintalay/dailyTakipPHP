#!/bin/bash
# ============================================================
# dailyTakip - Yeni PostgreSQL sunucusuna gecis scripti
#
# Dump mevcut oldugu icin sadece: kullanici (rol) + veritabani
# olusturulur; tablolar/veriler dump'tan yuklenir.
#
# Kullanim (root/sudo gerekir):
#   sudo ./setup_new_pg.sh init                # rol + bos DB olustur
#   sudo ./setup_new_pg.sh restore <dump.dosya> # dump yukle + sahiplik duzelt
#   sudo ./setup_new_pg.sh owner-fix           # sadece sahiplik/izin duzelt
#   ./setup_new_pg.sh test                     # uygulama kullanicisiyla test
#
# Ortam degiskenleri (istege bagli):
#   DB_NAME=dailytakip DB_USER=dailytakip_user DB_PASS=... \
#   DB_HOST=127.0.0.1 DB_PORT=5432 sudo -E ./setup_new_pg.sh init
# ============================================================
set -e

DB_NAME="${DB_NAME:-dailytakip}"
DB_USER="${DB_USER:-dailytakip_user}"
DB_PASS="${DB_PASS:-}"
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-5432}"

# Gecerli rol adi zorunlu (SQL enjeksiyonuna karsi basit dogrulama)
if ! [[ "$DB_USER" =~ ^[a-z_][a-z0-9_]*$ ]]; then
    echo "HATA: DB_USER gecerli bir PostgreSQL rol adi olamaz: '$DB_USER'"
    exit 1
fi

PSQL="sudo -u postgres psql -v ON_ERROR_STOP=1 -tA"
CMD="${1:-init}"

escape_sql() { printf '%s' "$1" | sed "s/'/''/g"; }

create_role_and_db() {
    local pass_sql
    pass_sql="$(escape_sql "$DB_PASS")"

    # 1) Rol
    if [ "$($PSQL -c "SELECT 1 FROM pg_roles WHERE rolname='$DB_USER'")" = "1" ]; then
        echo "  * Rol '$DB_USER' zaten var, sifre guncelleniyor..."
        $PSQL -c "ALTER ROLE \"$DB_USER\" WITH LOGIN PASSWORD '$pass_sql';"
    else
        echo "  + Rol olusturuluyor: $DB_USER"
        $PSQL -c "CREATE ROLE \"$DB_USER\" WITH LOGIN PASSWORD '$pass_sql';"
    fi

    # 2) Veritabani (UTF8 - Turkce karakterler icin zorunlu)
    if [ "$($PSQL -c "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'")" = "1" ]; then
        echo "  * Veritabani '$DB_NAME' zaten var, sahiplik ayarlaniyor..."
        $PSQL -c "ALTER DATABASE \"$DB_NAME\" OWNER TO \"$DB_USER\";"
    else
        # Locale'i template1'den miras al (C degilse LOWER()/siralamalar dogru calisir)
        local loc col ctype
        loc=$($PSQL -c "SELECT datcollate || '|' || datctype FROM pg_database WHERE datname='template1';")
        col=$(printf '%s' "$loc" | cut -d'|' -f1)
        ctype=$(printf '%s' "$loc" | cut -d'|' -f2)
        [ -z "$col" ] && col="C"
        [ -z "$ctype" ] && ctype="C"
        echo "  + Veritabani olusturuluyor: $DB_NAME (UTF8, locale: $col, owner: $DB_USER)"
        $PSQL -c "CREATE DATABASE \"$DB_NAME\" OWNER \"$DB_USER\" ENCODING 'UTF8' LC_COLLATE '$col' LC_CTYPE '$ctype' TEMPLATE template0;"
    fi
}

fix_ownership() {
    echo "  * public icindeki tablo/sequence/view sahipligi '$DB_USER' yapiliyor..."
    $PSQL -d "$DB_NAME" <<SQL
DO \$\$
DECLARE r RECORD;
BEGIN
    FOR r IN SELECT tablename FROM pg_tables WHERE schemaname = 'public' LOOP
        EXECUTE format('ALTER TABLE public.%I OWNER TO $DB_USER', r.tablename);
    END LOOP;
    FOR r IN SELECT sequence_name FROM information_schema.sequences
             WHERE sequence_schema = 'public' LOOP
        EXECUTE format('ALTER SEQUENCE public.%I OWNER TO $DB_USER', r.sequence_name);
    END LOOP;
    FOR r IN SELECT viewname FROM pg_views WHERE schemaname = 'public' LOOP
        EXECUTE format('ALTER VIEW public.%I OWNER TO $DB_USER', r.viewname);
    END LOOP;
END
\$\$;
SQL
    $PSQL -d "$DB_NAME" -c "GRANT ALL PRIVILEGES ON DATABASE \"$DB_NAME\" TO \"$DB_USER\";"
    echo "  + Tamam"
}

case "$CMD" in
init)
    echo "== [1/3] Rol + veritabani =="
    if [ -z "$DB_PASS" ]; then
        echo "DB_USER '$DB_USER' icin sifre girin (Enter = rastgele):"
        read -s DB_PASS
        if [ -z "$DB_PASS" ]; then
            DB_PASS=$(openssl rand -base64 18 | tr -d /=+ | cut -c1-20)
            echo "(rastgele olusturuldu)"
        fi
        echo ""
    fi
    create_role_and_db

    echo "== [2/3] pg_hba/ip uyarilari =="
    ENC=$($PSQL -c "SHOW password_encryption;" 2>/dev/null || echo "md5")
    echo "  password_encryption = $ENC"
    IP=$(hostname -I 2>/dev/null | awk '{print $1}')
    if [ -n "$IP" ] && [ "$IP" != "127.0.0.1" ] && [ "$IP" != "::1" ]; then
        echo "  Web sunucusu bu makine degilse /etc/postgresql/*/main/pg_hba.conf icine ekleyin:"
        echo "    host  $DB_NAME  $DB_USER  <WEB_SUNUCU_IP>/32  $ENC"
        echo "  ve postgresql.conf: listen_addresses = '*'   (sonra: sudo systemctl reload postgresql)"
    fi

    echo "== [3/3] Test =="
    if PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -c "SELECT 1;" >/dev/null 2>&1; then
        echo "  OK - $DB_USER@$DB_HOST:$DB_PORT/$DB_NAME baglantisi calisiyor"
    else
        echo "  UYARI: baglanti testi basarisiz (pg_hba? uygulama makinesinden mi deniyorsunuz?)"
    fi
    echo ""
    echo "Sonraki adim:  sudo ./setup_new_pg.sh restore /yol/dailytakip.dump"
    ;;

restore)
    FILE="${2:-}"
    if [ -z "$FILE" ] || [ ! -f "$FILE" ]; then
        echo "Kullanim: sudo ./setup_new_pg.sh restore /yol/dailytakip.dump"
        exit 1
    fi
    # postgres kullanisisi okuyabilsin diye /tmp'ye kopyala
    STAGE="/tmp/dailytakip_restore.$$.dump"
    cp "$FILE" "$STAGE"
    chown postgres:postgres "$STAGE"
    chmod 600 "$STAGE"

    echo "== [1/2] Dump yukleniyor: $FILE =="
    if [ "$(head -c 5 "$STAGE")" = "PGDMP" ]; then
        # pg_dump ozel format
        sudo -u postgres pg_restore --no-owner -d "$DB_NAME" "$STAGE" || true
        # --no-owner: objeleri restore eden (postgres) olusturur; asagida sahiplik duzeltilecek
    elif [ "$(head -c 2 "$STAGE" | od -An -tx1 | tr -d ' ')" = "1f8b" ]; then
        # gzip'li düz SQL: dump.sql.gz
        gunzip -c "$STAGE" | sudo -u postgres psql -d "$DB_NAME" || true
    else
        # düz SQL: dump.sql
        sudo -u postgres psql -d "$DB_NAME" -f "$STAGE" || true
    fi
    rm -f "$STAGE"

    echo "== [2/2] Sahiplik duzeltiliyor =="
    fix_ownership

    TABLES=$($PSQL -d "$DB_NAME" -c "SELECT count(*) FROM pg_tables WHERE schemaname='public';")
    ROWS=$($PSQL -d "$DB_NAME" -c "SELECT count(*) FROM users;" 2>/dev/null || echo "?")
    echo "  Tablo: $TABLES | users kaydi: $ROWS"
    echo "  OK - restore tamamlandi"
    ;;

owner-fix)
    fix_ownership
    ;;

test)
    echo "Baglanti testi: $DB_USER@$DB_HOST:$DB_PORT/$DB_NAME"
    if [ -z "$DB_PASS" ]; then
        echo -n "Sifre: "
        read -s DB_PASS
        echo ""
    fi
    PGPASSWORD="$DB_PASS" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" \
        -c "\dt" -c "SELECT count(*) AS users FROM users;"
    ;;

*)
    echo "Kullanim: sudo ./setup_new_pg.sh {init|restore <dump>|owner-fix|test}"
    exit 1
    ;;
esac
