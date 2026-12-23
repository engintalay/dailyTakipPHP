-- PostgreSQL Schema for dailyTakip v2
-- Target: PostgreSQL 9.2+
-- NOT: PostgreSQL 9.2'de "CREATE TABLE IF NOT EXISTS" ve "CREATE INDEX IF NOT EXISTS" desteklenmez
-- Bu scripti ilk kez çalıştırıyorsanız, tabloları manuel kontrol ederek çalıştırın

-- ============================================
-- 1. PROJECTS TABLE
-- ============================================
CREATE TABLE projects (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    slug VARCHAR(255) NOT NULL UNIQUE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 2. USERS TABLE
-- ============================================
CREATE TABLE users (
    id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    global_role VARCHAR(20) DEFAULT NULL,
    user_type VARCHAR(20) DEFAULT 'PROGRAMMER' CHECK (user_type IS NULL OR user_type IN ('PROGRAMMER', 'ANALYST', 'OTHER')),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 3. PROJECT_MEMBERS TABLE
-- ============================================
CREATE TABLE project_members (
    id SERIAL PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    role VARCHAR(20) NOT NULL CHECK (role IN ('PROJECT_MANAGER', 'COORDINATOR', 'MEMBER', 'VIEWER')),
    viewer_scope VARCHAR(10) DEFAULT NULL CHECK (viewer_scope IS NULL OR viewer_scope IN ('MANAGER', 'USER')),
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    UNIQUE(project_id, user_id)
);

-- ============================================
-- 4. COORDINATOR_MANAGER TABLE
-- ============================================
CREATE TABLE coordinator_manager (
    coordinator_user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    manager_user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    PRIMARY KEY (coordinator_user_id, manager_user_id)
);

-- ============================================
-- 5. DAILY NOTES
-- ============================================
CREATE TABLE daily_notes (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    content TEXT NOT NULL,
    tags TEXT DEFAULT '',
    jira_link TEXT DEFAULT '',
    files TEXT DEFAULT '[]',
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 6. DAILY STATUSES
-- ============================================
CREATE TABLE daily_statuses (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    type VARCHAR(20) NOT NULL CHECK (type IN ('OFFICE', 'REMOTE', 'LEAVE', 'HOLIDAY', 'SICK')),
    secondary_type VARCHAR(20) DEFAULT NULL CHECK (secondary_type IS NULL OR secondary_type IN ('OFFICE', 'REMOTE', 'LEAVE', 'HOLIDAY', 'SICK')),
    leave_type VARCHAR(30) DEFAULT NULL,
    note TEXT DEFAULT '',
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 7. ATTENDANCES
-- ============================================
CREATE TABLE attendances (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    present BOOLEAN DEFAULT TRUE,
    note TEXT DEFAULT '',
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 8. TODOS
-- ============================================
CREATE TABLE todos (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    parent_id VARCHAR(50) DEFAULT NULL REFERENCES todos(id) ON DELETE SET NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT DEFAULT '',
    creator_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    assigned_to VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    status VARCHAR(20) NOT NULL DEFAULT 'TODO' CHECK (status IN ('TODO', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    priority VARCHAR(10) NOT NULL DEFAULT 'NORMAL' CHECK (priority IN ('LOW', 'NORMAL', 'HIGH')),
    due_date DATE DEFAULT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    completed_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL
);

-- ============================================
-- 9. ON-CALL
-- ============================================
CREATE TABLE on_call (
    id SERIAL PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    UNIQUE(project_id, date)
);

-- ============================================
-- 10. ON-CALL TEAM
-- ============================================
CREATE TABLE on_call_team (
    id SERIAL PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    UNIQUE(project_id, user_id)
);

-- ============================================
-- 11. HOLIDAYS
-- ============================================
CREATE TABLE holidays (
    id SERIAL PRIMARY KEY,
    project_id INTEGER DEFAULT NULL REFERENCES projects(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    name VARCHAR(255) NOT NULL,
    is_global BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    UNIQUE(project_id, date)
);

-- ============================================
-- 12. JIRA TASKS
-- ============================================
CREATE TABLE jira_tasks (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    jira_link TEXT NOT NULL,
    title TEXT NOT NULL,
    priority VARCHAR(10) NOT NULL DEFAULT 'NORMAL' CHECK (priority IN ('LOW', 'NORMAL', 'HIGH')),
    assigned_to VARCHAR(50) DEFAULT NULL REFERENCES users(id) ON DELETE SET NULL,
    assigned_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW(),
    created_by VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE
);

-- ============================================
-- 13. EVALUATION PERIODS
-- ============================================
CREATE TABLE evaluation_periods (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 14. EVALUATION CRITERIA
-- ============================================
CREATE TABLE evaluation_criteria (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT DEFAULT '',
    weight INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- 15. EVALUATIONS
-- ============================================
CREATE TABLE evaluations (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    period_id VARCHAR(50) NOT NULL REFERENCES evaluation_periods(id) ON DELETE CASCADE,
    scores TEXT NOT NULL,
    notes TEXT DEFAULT '',
    evaluated_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE DEFAULT NOW()
);

-- ============================================
-- INDEXES
-- ============================================
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_users_global_role ON users(global_role);

CREATE INDEX idx_project_members_user ON project_members(user_id);
CREATE INDEX idx_project_members_project ON project_members(project_id);

CREATE INDEX idx_daily_notes_project ON daily_notes(project_id);
CREATE INDEX idx_daily_notes_user ON daily_notes(user_id);
CREATE INDEX idx_daily_notes_date ON daily_notes(date);

CREATE INDEX idx_daily_statuses_project ON daily_statuses(project_id);
CREATE INDEX idx_daily_statuses_user ON daily_statuses(user_id);
CREATE INDEX idx_daily_statuses_date ON daily_statuses(date);

CREATE INDEX idx_attendances_project ON attendances(project_id);
CREATE INDEX idx_attendances_user ON attendances(user_id);
CREATE INDEX idx_attendances_date ON attendances(date);

CREATE INDEX idx_todos_project ON todos(project_id);
CREATE INDEX idx_todos_creator ON todos(creator_id);
CREATE INDEX idx_todos_assigned ON todos(assigned_to);
CREATE INDEX idx_todos_status ON todos(status);
CREATE INDEX idx_todos_due_date ON todos(due_date);

CREATE INDEX idx_on_call_project ON on_call(project_id);
CREATE INDEX idx_on_call_date ON on_call(date);

CREATE INDEX idx_on_call_team_project ON on_call_team(project_id);

CREATE INDEX idx_holidays_date ON holidays(date);

CREATE INDEX idx_jira_tasks_project ON jira_tasks(project_id);
CREATE INDEX idx_jira_tasks_assigned ON jira_tasks(assigned_to);
CREATE INDEX idx_jira_tasks_status ON jira_tasks(status);

CREATE INDEX idx_evaluation_periods_project ON evaluation_periods(project_id);
CREATE INDEX idx_evaluation_periods_date ON evaluation_periods(start_date, end_date);

CREATE INDEX idx_evaluation_criteria_project ON evaluation_criteria(project_id);

CREATE INDEX idx_evaluations_project ON evaluations(project_id);
CREATE INDEX idx_evaluations_user ON evaluations(user_id);
CREATE INDEX idx_evaluations_period ON evaluations(period_id);

-- ============================================
-- 16. SUPPORT REQUESTS (Destek & Talep)
-- ============================================
CREATE TABLE support_requests (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER REFERENCES projects(id) ON DELETE CASCADE,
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

CREATE TABLE support_request_comments (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER REFERENCES projects(id) ON DELETE CASCADE,
    request_id VARCHAR(50) NOT NULL REFERENCES support_requests(id) ON DELETE CASCADE,
    user_id VARCHAR(50) NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    comment_type VARCHAR(20) NOT NULL DEFAULT 'COMMENT' CHECK (comment_type IN ('COMMENT', 'CREATED', 'STATUS', 'ASSIGNEE', 'PRIORITY', 'DUE_DATE')),
    comment TEXT NOT NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE TABLE support_request_attachments (
    id VARCHAR(50) PRIMARY KEY,
    project_id INTEGER REFERENCES projects(id) ON DELETE CASCADE,
    request_id VARCHAR(50) NOT NULL REFERENCES support_requests(id) ON DELETE CASCADE,
    file_name VARCHAR(255) NOT NULL,
    file_path VARCHAR(500) NOT NULL,
    mime_type VARCHAR(100) NOT NULL DEFAULT 'application/octet-stream',
    file_size BIGINT NOT NULL DEFAULT 0,
    uploaded_by VARCHAR(50) DEFAULT NULL REFERENCES users(id) ON DELETE SET NULL,
    created_at TIMESTAMP WITHOUT TIME ZONE NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_support_requests_project ON support_requests(project_id);
CREATE INDEX idx_support_requests_status ON support_requests(status);
CREATE INDEX idx_support_requests_assignee ON support_requests(assignee_id);
CREATE INDEX idx_support_requests_reporter ON support_requests(reporter_id);
CREATE INDEX idx_support_request_comments_request ON support_request_comments(request_id);
CREATE INDEX idx_support_request_comments_project ON support_request_comments(project_id);
CREATE INDEX idx_support_request_attachments_request ON support_request_attachments(request_id);
CREATE INDEX idx_support_request_attachments_project ON support_request_attachments(project_id);

-- ============================================
-- 17. LOGIN LOGS
-- ============================================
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

CREATE INDEX idx_login_logs_created_at ON login_logs(created_at DESC);
CREATE INDEX idx_login_logs_user_id ON login_logs(user_id, created_at DESC);

-- ============================================
-- 18. ACTIVITY LOGS
-- ============================================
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

CREATE INDEX idx_activity_logs_created_at ON activity_logs(created_at DESC);
CREATE INDEX idx_activity_logs_user_id ON activity_logs(user_id, created_at DESC);
CREATE INDEX idx_activity_logs_project_id ON activity_logs(project_id, created_at DESC);
CREATE INDEX idx_activity_logs_action ON activity_logs(action, created_at DESC);
