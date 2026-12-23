-- ============================================
-- dailyTakip - Destek & Talep modulunu global yap
-- Calistirma: sudo -u postgres psql -d dailytakip -f migration_support_requests_global.sql
-- PostgreSQL 9.2+ uyumlu (idempotent)
-- ============================================

-- project_id artik zorunlu degil (global talepler)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'support_requests'
          AND column_name = 'project_id' AND is_nullable = 'NO'
    ) THEN
        ALTER TABLE support_requests ALTER COLUMN project_id DROP NOT NULL;
    END IF;
END $$;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'support_request_comments'
          AND column_name = 'project_id' AND is_nullable = 'NO'
    ) THEN
        ALTER TABLE support_request_comments ALTER COLUMN project_id DROP NOT NULL;
    END IF;
END $$;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'support_request_attachments'
          AND column_name = 'project_id' AND is_nullable = 'NO'
    ) THEN
        ALTER TABLE support_request_attachments ALTER COLUMN project_id DROP NOT NULL;
    END IF;
END $$;

-- Mevcut kayitlar korunur (project_id degeri kalir, sadece global gorunurluk saglanir).
