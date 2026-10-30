-- ============================================
-- dailyTakip v2.1 upgrade
-- Kullanim: sudo -u postgres psql -d dailytakip -f upgrade_v2_1.sql
-- PostgreSQL 9.2+ uyumlu (IF NOT EXISTS'siz ALTER)
-- ============================================

-- 1) Kullanici tipi (programci / analist / diger)
--    Mevcut tum kayitlar PROGRAMMER olarak isaretlenir.
DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns
        WHERE table_name = 'users' AND column_name = 'user_type'
    ) THEN
        ALTER TABLE users ADD COLUMN user_type VARCHAR(20) DEFAULT 'PROGRAMMER';
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM pg_constraint WHERE conname = 'users_user_type_check'
    ) THEN
        ALTER TABLE users ADD CONSTRAINT users_user_type_check
            CHECK (user_type IS NULL OR user_type IN ('PROGRAMMER', 'ANALYST', 'OTHER'));
    END IF;
END $$;

UPDATE users SET user_type = 'PROGRAMMER' WHERE user_type IS NULL;

-- 2) Koordinator-manager hiyerarsisi tablosu (v2 semasinda vardi; yoksa olustur)
CREATE TABLE IF NOT EXISTS coordinator_manager (
    coordinator_user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    manager_user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (coordinator_user_id, manager_user_id)
);
