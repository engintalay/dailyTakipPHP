-- ============================================
-- dailyTakip - Destek & Talep modulu
-- Calistirma: sudo -u postgres psql -d dailytakip -f migration_support_requests.sql
-- PostgreSQL 9.2+ uyumlu (idempotent)
-- ============================================

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'support_requests'
    ) THEN
        CREATE TABLE support_requests (
            id VARCHAR(50) PRIMARY KEY,
            project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
            type VARCHAR(20) NOT NULL DEFAULT 'BUG' CHECK (type IN ('BUG', 'FEATURE', 'IMPROVEMENT', 'SUPPORT')),
            title VARCHAR(255) NOT NULL,
            module VARCHAR(100) NOT NULL DEFAULT '',
            environment VARCHAR(20) NOT NULL DEFAULT 'TEST' CHECK (environment IN ('TEST', 'PROD', 'LOCAL')),
            priority VARCHAR(10) NOT NULL DEFAULT 'NORMAL' CHECK (priority IN ('LOW', 'NORMAL', 'HIGH', 'CRITICAL')),
            status VARCHAR(20) NOT NULL DEFAULT 'NEW' CHECK (status IN ('NEW', 'TRIAGED', 'PLANNED', 'IN_PROGRESS', 'IN_TEST', 'DONE', 'REJECTED')),
            description TEXT NOT NULL DEFAULT '',
            steps_to_reproduce TEXT NOT NULL DEFAULT '',
            expected_result TEXT NOT NULL DEFAULT '',
            actual_result TEXT NOT NULL DEFAULT '',
            business_rules TEXT NOT NULL DEFAULT '',
            acceptance_criteria TEXT NOT NULL DEFAULT '',
            related_files TEXT NOT NULL DEFAULT '',
            reporter_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            assignee_id VARCHAR(50) DEFAULT NULL REFERENCES users(id) ON DELETE SET NULL,
            due_date DATE DEFAULT NULL,
            reference_link TEXT NOT NULL DEFAULT '',
            resolution_note TEXT NOT NULL DEFAULT '',
            created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
            updated_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW(),
            resolved_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'support_request_comments'
    ) THEN
        CREATE TABLE support_request_comments (
            id VARCHAR(50) PRIMARY KEY,
            project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
            request_id VARCHAR(50) NOT NULL REFERENCES support_requests(id) ON DELETE CASCADE,
            user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
            comment_type VARCHAR(20) NOT NULL DEFAULT 'COMMENT' CHECK (comment_type IN ('COMMENT', 'CREATED', 'STATUS', 'ASSIGNEE', 'PRIORITY', 'DUE_DATE')),
            comment TEXT NOT NULL,
            created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.tables
        WHERE table_schema = 'public' AND table_name = 'support_request_attachments'
    ) THEN
        CREATE TABLE support_request_attachments (
            id VARCHAR(50) PRIMARY KEY,
            project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
            request_id VARCHAR(50) NOT NULL REFERENCES support_requests(id) ON DELETE CASCADE,
            file_name VARCHAR(255) NOT NULL,
            file_path VARCHAR(500) NOT NULL,
            mime_type VARCHAR(100) NOT NULL DEFAULT 'application/octet-stream',
            file_size BIGINT NOT NULL DEFAULT 0,
            uploaded_by VARCHAR(50) DEFAULT NULL REFERENCES users(id) ON DELETE SET NULL,
            created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_requests_project') THEN
        CREATE INDEX idx_support_requests_project ON support_requests(project_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_requests_status') THEN
        CREATE INDEX idx_support_requests_status ON support_requests(status);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_requests_assignee') THEN
        CREATE INDEX idx_support_requests_assignee ON support_requests(assignee_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_requests_reporter') THEN
        CREATE INDEX idx_support_requests_reporter ON support_requests(reporter_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_request_comments_request') THEN
        CREATE INDEX idx_support_request_comments_request ON support_request_comments(request_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_request_comments_project') THEN
        CREATE INDEX idx_support_request_comments_project ON support_request_comments(project_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_request_attachments_request') THEN
        CREATE INDEX idx_support_request_attachments_request ON support_request_attachments(request_id);
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_class WHERE relname = 'idx_support_request_attachments_project') THEN
        CREATE INDEX idx_support_request_attachments_project ON support_request_attachments(project_id);
    END IF;
END $$;
