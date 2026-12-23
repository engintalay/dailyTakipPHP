-- ============================================
-- dailyTakip - Durum kaydina 2. giris ve izin turu
-- Calistirma: PGPASSWORD='<DB_PASS>' psql -h 127.0.0.1 -p 5432 -U dailytakip_user -d dailytakip -f migration_daily_status_secondary.sql
-- PostgreSQL 9.2+ uyumlu (idempotent)
-- ============================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema='public' AND table_name='daily_statuses' AND column_name='secondary_type'
    ) THEN
        ALTER TABLE daily_statuses ADD COLUMN secondary_type VARCHAR(20) DEFAULT NULL;
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint
        WHERE conname = 'chk_daily_statuses_secondary_type'
          AND conrelid = 'daily_statuses'::regclass
    ) THEN
        ALTER TABLE daily_statuses
            ADD CONSTRAINT chk_daily_statuses_secondary_type
            CHECK (secondary_type IS NULL OR secondary_type IN ('OFFICE','REMOTE','LEAVE','HOLIDAY','SICK'));
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema='public' AND table_name='daily_statuses' AND column_name='leave_type'
    ) THEN
        ALTER TABLE daily_statuses ADD COLUMN leave_type VARCHAR(30) DEFAULT NULL;
    END IF;
END $$;
