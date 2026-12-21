-- ============================================
-- dailyTakip - Kullanici islem kayitlari (audit/activity)
-- Calistirma:
--   PGPASSWORD='2nYrLFSwkzS6KY3A' psql -h 127.0.0.1 -p 5432 -U dailytakip_user -d dailytakip -f migration_activity_logs.sql
-- PostgreSQL 9.2+ uyumlu (idempotent)
-- ============================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'activity_logs'
    ) THEN
        CREATE TABLE activity_logs (
            id BIGSERIAL PRIMARY KEY,
            project_id INTEGER REFERENCES projects(id) ON DELETE SET NULL,
            user_id VARCHAR(50) REFERENCES users(id) ON DELETE SET NULL,
            user_name VARCHAR(255) NOT NULL DEFAULT '',
            user_email VARCHAR(255) NOT NULL DEFAULT '',
            user_role VARCHAR(50) NOT NULL DEFAULT '',
            ip_address VARCHAR(64) NOT NULL DEFAULT '',
            method VARCHAR(10) NOT NULL DEFAULT '',
            path TEXT NOT NULL DEFAULT '',
            action VARCHAR(100) NOT NULL DEFAULT '',
            entity_type VARCHAR(100) NOT NULL DEFAULT '',
            entity_id VARCHAR(100) NOT NULL DEFAULT '',
            details TEXT NOT NULL DEFAULT '',
            user_agent TEXT NOT NULL DEFAULT '',
            created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_activity_logs_created_at') THEN
        CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at DESC);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_activity_logs_user_id') THEN
        CREATE INDEX idx_activity_logs_user_id ON activity_logs(user_id, created_at DESC);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_activity_logs_project_id') THEN
        CREATE INDEX idx_activity_logs_project_id ON activity_logs(project_id, created_at DESC);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_activity_logs_action') THEN
        CREATE INDEX idx_activity_logs_action ON activity_logs(action, created_at DESC);
    END IF;
END $$;
