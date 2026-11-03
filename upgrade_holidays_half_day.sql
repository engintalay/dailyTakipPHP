-- ============================================
-- Tatillere "yarim gun" alani
-- Kullanim: sudo -u postgres psql -d dailytakip -f upgrade_holidays_half_day.sql
-- PostgreSQL 9.2+ uyumlu (IF NOT EXISTS'siz ALTER)
-- ============================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'holidays' AND column_name = 'is_half_day'
    ) THEN
        ALTER TABLE holidays ADD COLUMN is_half_day BOOLEAN DEFAULT FALSE;
    END IF;
END $$;

UPDATE holidays SET is_half_day = FALSE WHERE is_half_day IS NULL;
