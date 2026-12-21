-- ============================================
-- dailyTakip - Login kayitlari (audit)
-- Calistirma:
--   PGPASSWORD='2nYrLFSwkzS6KY3A' psql -h 127.0.0.1 -p 5432 -U dailytakip_user -d dailytakip -f migration_login_logs.sql
-- PostgreSQL 9.2+ uyumlu (idempotent)
-- ============================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'login_logs'
    ) THEN
        CREATE TABLE login_logs (
            id BIGSERIAL PRIMARY KEY,
            user_id VARCHAR(50) REFERENCES users(id) ON DELETE SET NULL,
            user_name VARCHAR(255) NOT NULL DEFAULT '',
            email VARCHAR(255) NOT NULL DEFAULT '',
            ip_address VARCHAR(64) NOT NULL DEFAULT '',
            user_agent TEXT NOT NULL DEFAULT '',
            success BOOLEAN NOT NULL DEFAULT TRUE,
            created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_login_logs_created_at') THEN
        CREATE INDEX idx_login_logs_created_at ON login_logs(created_at DESC);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_login_logs_user_id') THEN
        CREATE INDEX idx_login_logs_user_id ON login_logs(user_id, created_at DESC);
    END IF;
END $$;
