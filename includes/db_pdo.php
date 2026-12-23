<?php
/**
 * PDO Database Layer for dailyTakip v2
 * MySQL/PostgreSQL compatible
 * Maintains backward compatibility with existing db.php function signatures
 * 
 * Migration strategy:
 * - New functions prefixed with db_pdo_ (internal use)
 * - Original functions remain for JSON fallback during migration
 * - Project_id added to all tables for multi-project support
 */

// Database configuration (falls back to defaults when root config.php is not loaded)
if (!defined('DB_TYPE')) {
    define('DB_TYPE', 'pgsql'); // 'pgsql' or 'mysql'
}
if (!defined('DB_HOST')) define('DB_HOST', '127.0.0.1');
if (!defined('DB_PORT')) define('DB_PORT', 5432);
if (!defined('DB_NAME')) define('DB_NAME', 'dailytakip');
if (!defined('DB_USER')) define('DB_USER', 'dailytakip_user');
if (!defined('DB_PASS')) define('DB_PASS', 'tXlsgawUZZW754Os');

// PDO connection instance
$_pdo_instance = null;

/**
 * Get PDO connection instance
 */
function db_pdo_connect() {
    global $_pdo_instance;
    
    if ($_pdo_instance !== null) {
        return $_pdo_instance;
    }
    
    try {
        if (DB_TYPE == 'pgsql') {
            $dsn = "pgsql:host=" . DB_HOST . ";port=" . DB_PORT . ";dbname=" . DB_NAME;
            $_pdo_instance = new PDO($dsn, DB_USER, DB_PASS);
        } else {
            $dsn = "mysql:host=" . DB_HOST . ";port=" . DB_PORT . ";dbname=" . DB_NAME . ";charset=utf8mb4";
            $_pdo_instance = new PDO($dsn, DB_USER, DB_PASS);
        }
        
        $_pdo_instance->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
        $_pdo_instance->setAttribute(PDO::ATTR_DEFAULT_FETCH_MODE, PDO::FETCH_ASSOC);
        
        return $_pdo_instance;
    } catch (PDOException $e) {
        error_log("Database connection failed: " . $e->getMessage());
        throw new Exception("Database connection failed: " . $e->getMessage());
    }
}

/**
 * Execute a query and return results
 */
function db_pdo_query($sql, $params = array()) {
    $pdo = db_pdo_connect();
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    return $stmt;
}

/**
 * Fetch single row
 */
function db_pdo_fetch($sql, $params = array()) {
    $stmt = db_pdo_query($sql, $params);
    return $stmt->fetch();
}

/**
 * Fetch all rows
 */
function db_pdo_fetchAll($sql, $params = array()) {
    $stmt = db_pdo_query($sql, $params);
    return $stmt->fetchAll();
}

/**
 * Insert and return last insert ID
 */
function db_pdo_insert($sql, $params = array()) {
    $pdo = db_pdo_connect();
    $stmt = $pdo->prepare($sql);
    $stmt->execute($params);
    return $pdo->lastInsertId();
}

/**
 * Generate a UUID-style id (same format as legacy generateId)
 */
function db_pdo_new_id() {
    return sprintf('%04x%04x-%04x-%04x-%04x-%04x%04x%04x',
        mt_rand(0, 0xffff), mt_rand(0, 0xffff),
        mt_rand(0, 0xffff),
        mt_rand(0, 0x0fff) | 0x4000,
        mt_rand(0, 0x3fff) | 0x8000,
        mt_rand(0, 0xffff), mt_rand(0, 0xffff), mt_rand(0, 0xffff)
    );
}

/**
 * Get current project ID from session
 * Defaults to project_id 1 for single-project setups
 */
function db_pdo_get_project_id() {
    if (isset($_SESSION['project_id'])) {
        return (int)$_SESSION['project_id'];
    }
    // Default to first project for backward compatibility
    return 1;
}

/**
 * Get accessible project IDs for current user
 */
function db_pdo_get_accessible_projects($userId) {
    $sql = "
        SELECT DISTINCT p.id, p.name, p.slug
        FROM projects p
        LEFT JOIN project_members pm ON p.id = pm.project_id
        WHERE pm.user_id = :user_id
        ORDER BY p.name
    ";
    $projects = db_pdo_fetchAll($sql, array('user_id' => $userId));
    return $projects;
}

/**
 * Get project by slug
 */
function db_pdo_get_project_by_slug($slug) {
    $sql = "SELECT * FROM projects WHERE slug = :slug AND is_active = true";
    return db_pdo_fetch($sql, array('slug' => $slug));
}

/**
 * Get project by ID
 */
function db_pdo_get_project($id) {
    $sql = "SELECT * FROM projects WHERE id = :id";
    return db_pdo_fetch($sql, array('id' => $id));
}

/**
 * Get all active projects
 */
function db_pdo_get_all_projects() {
    $sql = "SELECT * FROM projects WHERE is_active = true ORDER BY name";
    return db_pdo_fetchAll($sql);
}

/**
 * Create project
 */
function db_pdo_create_project($name, $slug) {
    $sql = "INSERT INTO projects (name, slug) VALUES (:name, :slug) RETURNING id";
    return db_pdo_insert($sql, array('name' => $name, 'slug' => $slug));
}

/**
 * Update project
 */
function db_pdo_update_project($id, $data) {
    $sets = array();
    $params = array('id' => $id);
    
    if (isset($data['name'])) {
        $sets[] = "name = :name";
        $params['name'] = $data['name'];
    }
    if (isset($data['slug'])) {
        $sets[] = "slug = :slug";
        $params['slug'] = $data['slug'];
    }
    if (isset($data['is_active'])) {
        $sets[] = "is_active = :is_active";
        $params['is_active'] = $data['is_active'] ? 1 : 0;
    }
    
    if (empty($sets)) {
        return db_pdo_get_project($id);
    }
    
    $sql = "UPDATE projects SET " . implode(', ', $sets) . " WHERE id = :id";
    db_pdo_query($sql, $params);
    return db_pdo_get_project($id);
}

/**
 * Delete project
 */
function db_pdo_delete_project($id) {
    $sql = "DELETE FROM projects WHERE id = :id";
    db_pdo_query($sql, array('id' => $id));
    return true;
}

/**
 * ==================== USER FUNCTIONS ====================
 */

/**
 * Get user by ID
 */
function db_pdo_get_user_by_id($id) {
    $sql = "SELECT * FROM users WHERE id = :id";
    $user = db_pdo_fetch($sql, array('id' => $id));
    return $user ? db_pdo_normalize_user($user) : null;
}

/**
 * Get user by email
 */
function db_pdo_get_user_by_email($email) {
    // Buyuk/kucuk harf duyarsiz: kayit sirasinda buyuk harf kullanilmis olsa bile giris calisir
    $sql = "SELECT * FROM users WHERE LOWER(email) = LOWER(:email) LIMIT 1";
    $user = db_pdo_fetch($sql, array('email' => trim($email)));
    return $user ? db_pdo_normalize_user($user) : null;
}

/**
 * Get all active users
 */
function db_pdo_get_all_users($activeOnly = true) {
    $sql = "SELECT * FROM users";
    if ($activeOnly) {
        $sql .= " WHERE is_active = true";
    }
    $sql .= " ORDER BY name";
    
    $users = db_pdo_fetchAll($sql);
    foreach ($users as &$user) {
        $user = db_pdo_normalize_user($user);
    }
    return $users;
}

/**
 * Get users that are members of the current project
 */
function db_pdo_get_project_users($activeOnly = true) {
    $project_id = db_pdo_get_project_id();

    $sql = "
        SELECT u.*
        FROM users u
        JOIN project_members pm ON pm.user_id = u.id
        WHERE pm.project_id = :project_id
    ";
    if ($activeOnly) {
        $sql .= " AND u.is_active = true";
    }
    $sql .= " ORDER BY u.name";

    $users = db_pdo_fetchAll($sql, array('project_id' => $project_id));
    foreach ($users as &$user) {
        $user = db_pdo_normalize_user($user);
    }
    return $users;
}

/**
 * Switch the active project for the current session.
 * Only active projects the user is a member of are accepted.
 */
function db_pdo_set_active_project($userId, $projectId) {
    $projectId = (int)$projectId;

    // SUPER_ADMIN can switch to any active project without membership
    $super = db_pdo_fetch(
        "SELECT u.global_role FROM users u WHERE u.id = :id",
        array('id' => $userId)
    );
    if ($super && isset($super['global_role']) && $super['global_role'] === 'SUPER_ADMIN') {
        $proj = db_pdo_fetch(
            "SELECT id FROM projects WHERE id = :id AND is_active = true",
            array('id' => $projectId)
        );
        if (!$proj) return false;
        $_SESSION['project_id'] = $projectId;
        return true;
    }

    $member = db_pdo_fetch(
        "SELECT pm.project_id FROM project_members pm
         JOIN projects p ON p.id = pm.project_id
         WHERE pm.user_id = :user_id AND pm.project_id = :project_id AND p.is_active = true",
        array('user_id' => $userId, 'project_id' => $projectId)
    );
    if (!$member) {
        return false;
    }
    $_SESSION['project_id'] = $projectId;
    return true;
}

/**
 * Normalize user data (convert boolean strings to actual booleans)
 */
function db_pdo_normalize_user($user) {
    if (isset($user['is_active'])) {
        $user['is_active'] = (bool)$user['is_active'];
    }
    if (!empty($user['global_role'])) {
        $user['role'] = $user['global_role'];
    } elseif (isset($user['id'])) {
        // Fall back to the project membership role for the active project
        $user['role'] = 'MEMBER';
        try {
            $member = db_pdo_fetch(
                "SELECT role FROM project_members WHERE project_id = ? AND user_id = ?",
                array(db_pdo_get_project_id(), $user['id'])
            );
            if ($member) {
                $user['role'] = $member['role'];
            }
        } catch (Exception $e) {
            // Keep default role when membership cannot be resolved
        }
    }
    return $user;
}

/**
 * Create user
 */
function db_pdo_create_user($id, $name, $email, $passwordHash, $globalRole = null, $userType = 'PROGRAMMER') {
    $sql = "
        INSERT INTO users (id, name, email, password_hash, global_role, user_type, is_active)
        VALUES (:id, :name, :email, :password_hash, :global_role, :user_type, true)
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'name' => $name,
        'email' => $email,
        'password_hash' => $passwordHash,
        'global_role' => $globalRole,
        'user_type' => $userType ? $userType : 'PROGRAMMER'
    ));
}

/**
 * Update user
 */
function db_pdo_update_user($id, $data) {
    $sets = array();
    $params = array('id' => $id);
    
    if (isset($data['name'])) {
        $sets[] = "name = :name";
        $params['name'] = $data['name'];
    }
    if (isset($data['email'])) {
        $sets[] = "email = :email";
        $params['email'] = $data['email'];
    }
    if (isset($data['role'])) {
        $sets[] = "global_role = :role";
        $params['role'] = $data['role'];
    }
    if (isset($data['is_active'])) {
        $sets[] = "is_active = :is_active";
        $params['is_active'] = $data['is_active'] ? 1 : 0;
    }
    if (isset($data['user_type']) && in_array($data['user_type'], array('PROGRAMMER', 'ANALYST', 'OTHER'), true)) {
        $sets[] = "user_type = :user_type";
        $params['user_type'] = $data['user_type'];
    }
    if (isset($data['password']) && !empty($data['password'])) {
        $sets[] = "password_hash = :password_hash";
        $params['password_hash'] = password_hash($data['password'], PASSWORD_BCRYPT, array('cost' => 12));
    }
    
    if (empty($sets)) {
        return db_pdo_get_user_by_id($id);
    }
    
    $sql = "UPDATE users SET " . implode(', ', $sets) . " WHERE id = :id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

/**
 * Delete user
 */
function db_pdo_delete_user($id) {
    $sql = "DELETE FROM users WHERE id = :id";
    db_pdo_query($sql, array('id' => $id));
    return true;
}

/**
 * ==================== COORDINATOR TEAMS ====================
 * coordinator_manager: coordinator_user_id yonetir, manager_user_id yonetilen kullanici
 */

function db_pdo_get_coordinator_team($coordinatorId) {
    $sql = "
        SELECT u.*, cm.created_at AS joined_at
        FROM coordinator_manager cm
        JOIN users u ON u.id = cm.manager_user_id
        WHERE cm.coordinator_user_id = :cid
        ORDER BY u.name
    ";
    $users = db_pdo_fetchAll($sql, array('cid' => $coordinatorId));
    foreach ($users as &$u) {
        $u = db_pdo_normalize_user($u);
    }
    return $users;
}

function db_pdo_get_user_coordinator($userId) {
    $sql = "
        SELECT cm.coordinator_user_id, u.name, u.email
        FROM coordinator_manager cm
        JOIN users u ON u.id = cm.coordinator_user_id
        WHERE cm.manager_user_id = :uid
        LIMIT 1
    ";
    return db_pdo_fetch($sql, array('uid' => $userId));
}

function db_pdo_is_coordinator_of($coordinatorId, $userId) {
    $row = db_pdo_fetch(
        "SELECT 1 AS ok FROM coordinator_manager WHERE coordinator_user_id = :cid AND manager_user_id = :uid",
        array('cid' => $coordinatorId, 'uid' => $userId)
    );
    return (bool)$row;
}

function db_pdo_set_user_coordinator($coordinatorId, $managerUserId) {
    // Bir kullanicinin tek ekip lideri olabilir: once diger atamalari sil
    db_pdo_query(
        "DELETE FROM coordinator_manager WHERE manager_user_id = :uid",
        array('uid' => $managerUserId)
    );
    db_pdo_query(
        "INSERT INTO coordinator_manager (coordinator_user_id, manager_user_id) VALUES (:cid, :uid)",
        array('cid' => $coordinatorId, 'uid' => $managerUserId)
    );
    return true;
}

function db_pdo_remove_user_coordinator($managerUserId) {
    db_pdo_query(
        "DELETE FROM coordinator_manager WHERE manager_user_id = :uid",
        array('uid' => $managerUserId)
    );
    return true;
}

/**
 * Projects where the given user is COORDINATOR
 */
function db_pdo_get_coordinator_projects($userId) {
    $sql = "
        SELECT p.id, p.name, p.slug, p.is_active
        FROM project_members pm
        JOIN projects p ON p.id = pm.project_id
        WHERE pm.user_id = :uid AND pm.role = 'COORDINATOR'
        ORDER BY p.name
    ";
    return db_pdo_fetchAll($sql, array('uid' => $userId));
}

/**
 * ==================== DAILY NOTES FUNCTIONS ====================
 */

function db_pdo_get_daily_notes($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT dn.*, u.name, u.email
        FROM daily_notes dn
        JOIN users u ON dn.user_id = u.id
        JOIN project_members pm ON pm.user_id = dn.user_id AND pm.project_id = dn.project_id
        WHERE dn.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['user_id'])) {
        $sql .= " AND dn.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['search'])) {
        $sql .= " AND LOWER(dn.content) LIKE LOWER(:search)";
        $params['search'] = '%' . $filters['search'] . '%';
    }
    if (!empty($filters['tag'])) {
        $sql .= " AND LOWER(dn.tags) LIKE LOWER(:tag)";
        $params['tag'] = '%' . $filters['tag'] . '%';
    }
    if (!empty($filters['start_date'])) {
        $sql .= " AND dn.date >= :start_date";
        $params['start_date'] = $filters['start_date'];
    }
    if (!empty($filters['end_date'])) {
        $sql .= " AND dn.date <= :end_date";
        $params['end_date'] = $filters['end_date'];
    }
    
    $sql .= " ORDER BY dn.date DESC, dn.created_at DESC";
    
    $notes = db_pdo_fetchAll($sql, $params);
    
    if (!empty($filters['limit'])) {
        $notes = array_slice($notes, 0, (int)$filters['limit']);
    }
    if (!empty($filters['offset'])) {
        $notes = array_slice($notes, (int)$filters['offset']);
    }
    
    return $notes;
}

function db_pdo_get_daily_note_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM daily_notes WHERE id = :id AND project_id = :project_id";
    $note = db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
    return $note;
}

function db_pdo_create_daily_note($id, $userId, $date, $content, $tags = '', $jiraLink = '', $files = '[]') {
    $project_id = db_pdo_get_project_id();
    $sql = "
        INSERT INTO daily_notes (id, project_id, user_id, date, content, tags, jira_link, files)
        VALUES (:id, :project_id, :user_id, :date, :content, :tags, :jira_link, :files)
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'user_id' => $userId,
        'date' => $date,
        'content' => $content,
        'tags' => $tags,
        'jira_link' => $jiraLink,
        'files' => $files
    ));
}

function db_pdo_update_daily_note($id, $data) {
    $project_id = db_pdo_get_project_id();
    
    $sets = array();
    $params = array('id' => $id, 'project_id' => $project_id);
    
    if (isset($data['date'])) {
        $sets[] = "date = :date";
        $params['date'] = $data['date'];
    }
    if (isset($data['content'])) {
        $sets[] = "content = :content";
        $params['content'] = $data['content'];
    }
    if (isset($data['tags'])) {
        $sets[] = "tags = :tags";
        $params['tags'] = $data['tags'];
    }
    if (isset($data['jira_link'])) {
        $sets[] = "jira_link = :jira_link";
        $params['jira_link'] = $data['jira_link'];
    }
    if (isset($data['files'])) {
        $sets[] = "files = :files";
        $params['files'] = $data['files'];
    }
    
    if (empty($sets)) {
        return db_pdo_get_daily_note_by_id($id);
    }
    
    $sql = "UPDATE daily_notes SET " . implode(', ', $sets) . " WHERE id = :id AND project_id = :project_id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

function db_pdo_delete_daily_note($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM daily_notes WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== DAILY STATUSES FUNCTIONS ====================
 */

function db_pdo_get_daily_statuses($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT ds.*, u.name, u.email
        FROM daily_statuses ds
        JOIN users u ON ds.user_id = u.id
        JOIN project_members pm ON pm.user_id = ds.user_id AND pm.project_id = ds.project_id
        WHERE ds.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['user_id'])) {
        $sql .= " AND ds.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['date'])) {
        $sql .= " AND ds.date = :date";
        $params['date'] = $filters['date'];
    }
    if (!empty($filters['start_date'])) {
        $sql .= " AND ds.date >= :start_date";
        $params['start_date'] = $filters['start_date'];
    }
    if (!empty($filters['end_date'])) {
        $sql .= " AND ds.date <= :end_date";
        $params['end_date'] = $filters['end_date'];
    }
    
    $sql .= " ORDER BY ds.date DESC";
    
    $statuses = db_pdo_fetchAll($sql, $params);
    
    if (!empty($filters['limit'])) {
        $statuses = array_slice($statuses, 0, (int)$filters['limit']);
    }
    
    return $statuses;
}

function db_pdo_get_daily_status_by_user_and_date($userId, $date) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM daily_statuses WHERE user_id = :user_id AND date = :date AND project_id = :project_id";
    return db_pdo_fetch($sql, array('user_id' => $userId, 'date' => $date, 'project_id' => $project_id));
}

function db_pdo_set_daily_status($userId, $date, $type, $note = '', $secondaryType = null, $leaveType = null) {
    $project_id = db_pdo_get_project_id();
    $secondaryType = ($secondaryType !== null && $secondaryType !== '') ? $secondaryType : null;
    $leaveType = ($leaveType !== null && $leaveType !== '') ? $leaveType : null;
    
    // Check if exists
    $existing = db_pdo_get_daily_status_by_user_and_date($userId, $date);
    
    if ($existing) {
        $sql = "
            UPDATE daily_statuses
            SET type = :type, note = :note, secondary_type = :secondary_type, leave_type = :leave_type
            WHERE user_id = :user_id AND date = :date AND project_id = :project_id
            RETURNING *
        ";
        return db_pdo_fetch($sql, array(
            'type' => $type,
            'note' => $note,
            'secondary_type' => $secondaryType,
            'leave_type' => $leaveType,
            'user_id' => $userId,
            'date' => $date,
            'project_id' => $project_id
        ));
    } else {
        $sql = "
            INSERT INTO daily_statuses (id, user_id, date, type, note, secondary_type, leave_type, project_id)
            VALUES (:id, :user_id, :date, :type, :note, :secondary_type, :leave_type, :project_id)
            RETURNING *
        ";
        return db_pdo_fetch($sql, array(
            'id' => db_pdo_new_id(),
            'user_id' => $userId,
            'date' => $date,
            'type' => $type,
            'note' => $note,
            'secondary_type' => $secondaryType,
            'leave_type' => $leaveType,
            'project_id' => $project_id
        ));
    }
}

function db_pdo_delete_daily_status($userId, $date) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM daily_statuses WHERE user_id = :user_id AND date = :date AND project_id = :project_id";
    db_pdo_query($sql, array('user_id' => $userId, 'date' => $date, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== ATTENDANCES FUNCTIONS ====================
 */

function db_pdo_get_attendances($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT a.*, u.name, u.email
        FROM attendances a
        JOIN users u ON a.user_id = u.id
        WHERE a.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['user_id'])) {
        $sql .= " AND a.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['start_date'])) {
        $sql .= " AND a.date >= :start_date";
        $params['start_date'] = $filters['start_date'];
    }
    if (!empty($filters['end_date'])) {
        $sql .= " AND a.date <= :end_date";
        $params['end_date'] = $filters['end_date'];
    }
    
    $sql .= " ORDER BY a.date DESC, a.user_id";
    
    return db_pdo_fetchAll($sql, $params);
}

function db_pdo_get_attendance_by_user_and_date($userId, $date) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM attendances WHERE user_id = :user_id AND date = :date AND project_id = :project_id";
    return db_pdo_fetch($sql, array('user_id' => $userId, 'date' => $date, 'project_id' => $project_id));
}

function db_pdo_set_attendance($userId, $date, $present = true, $note = '') {
    $project_id = db_pdo_get_project_id();
    
    $existing = db_pdo_get_attendance_by_user_and_date($userId, $date);
    
    if ($existing) {
        $sql = "
            UPDATE attendances SET present = :present, note = :note
            WHERE user_id = :user_id AND date = :date AND project_id = :project_id
            RETURNING *
        ";
        return db_pdo_fetch($sql, array(
            'present' => $present ? 1 : 0,
            'note' => $note,
            'user_id' => $userId,
            'date' => $date,
            'project_id' => $project_id
        ));
    } else {
        $sql = "
            INSERT INTO attendances (id, user_id, date, present, note, project_id)
            VALUES (:id, :user_id, :date, :present, :note, :project_id)
            RETURNING *
        ";
        return db_pdo_fetch($sql, array(
            'id' => db_pdo_new_id(),
            'user_id' => $userId,
            'date' => $date,
            'present' => $present ? 1 : 0,
            'note' => $note,
            'project_id' => $project_id
        ));
    }
}

/**
 * ==================== TODOS FUNCTIONS ====================
 */

function db_pdo_get_todos($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT t.*, 
               uc.name as creator_name, 
               ua.name as assignee_name
        FROM todos t
        JOIN users uc ON t.creator_id = uc.id
        JOIN users ua ON t.assigned_to = ua.id
        WHERE t.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['assigned_to'])) {
        $sql .= " AND t.assigned_to = :assigned_to";
        $params['assigned_to'] = $filters['assigned_to'];
    }
    if (!empty($filters['creator_id'])) {
        $sql .= " AND t.creator_id = :creator_id";
        $params['creator_id'] = $filters['creator_id'];
    }
    if (!empty($filters['parent_id'])) {
        $sql .= " AND t.parent_id = :parent_id";
        $params['parent_id'] = $filters['parent_id'];
    }
    if (!empty($filters['status'])) {
        $sql .= " AND t.status = :status";
        $params['status'] = $filters['status'];
    }
    if (empty($filters['include_done'])) {
        $sql .= " AND t.status NOT IN ('COMPLETED', 'CANCELLED')";
    }
    
    $sql .= " ORDER BY 
        CASE WHEN t.status IN ('COMPLETED', 'CANCELLED') THEN 1 ELSE 0 END,
        t.created_at DESC
    ";
    
    return db_pdo_fetchAll($sql, $params);
}

function db_pdo_get_todo_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM todos WHERE id = :id AND project_id = :project_id";
    return db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
}

/**
 * Dashboard icin todo sayaclari (tek sorgu, proje bazli).
 * - assigned_open:    bana atanan ve acik (TODO / IN_PROGRESS)
 * - assigned_pending: bana atanan ama henuz baslamamis (TODO)
 * - delegated_pending: baska birine atadigim ve henuz baslamamis (TODO)
 */
function db_pdo_get_todo_counts($userId) {
    $project_id = db_pdo_get_project_id();
    $sql = "
        SELECT
            SUM(CASE WHEN assigned_to = :uid AND status IN ('TODO', 'IN_PROGRESS') THEN 1 ELSE 0 END) AS assigned_open,
            SUM(CASE WHEN assigned_to = :uid AND status = 'TODO' THEN 1 ELSE 0 END) AS assigned_pending,
            SUM(CASE WHEN creator_id = :uid AND assigned_to <> :uid AND status = 'TODO' THEN 1 ELSE 0 END) AS delegated_pending
        FROM todos
        WHERE project_id = :project_id
    ";
    $row = db_pdo_fetch($sql, array('uid' => $userId, 'project_id' => $project_id));
    return array(
        'assigned_open'    => isset($row['assigned_open']) && $row['assigned_open'] !== null ? (int)$row['assigned_open'] : 0,
        'assigned_pending' => isset($row['assigned_pending']) && $row['assigned_pending'] !== null ? (int)$row['assigned_pending'] : 0,
        'delegated_pending'=> isset($row['delegated_pending']) && $row['delegated_pending'] !== null ? (int)$row['delegated_pending'] : 0,
    );
}

function db_pdo_create_todo($id, $creatorId, $title, $description = '', $assignedTo = '', $dueDate = '', $priority = 'NORMAL', $parentId = '') {
    $project_id = db_pdo_get_project_id();
    $assignedTo = $assignedTo ? $assignedTo : $creatorId;

    $sql = "
        INSERT INTO todos (
            id, project_id, parent_id, title, description,
            creator_id, assigned_to, status, priority, due_date
        ) VALUES (
            :id, :project_id, :parent_id, :title, :description,
            :creator_id, :assigned_to, 'TODO', :priority, :due_date
        ) RETURNING *
    ";

    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'parent_id' => $parentId !== '' && $parentId !== null ? $parentId : null,
        'title' => $title,
        'description' => $description,
        'creator_id' => $creatorId,
        'assigned_to' => $assignedTo,
        'priority' => in_array($priority, array('LOW', 'NORMAL', 'HIGH')) ? $priority : 'NORMAL',
        'due_date' => $dueDate !== '' && $dueDate !== null ? $dueDate : null
    ));
}

function db_pdo_update_todo($id, $data) {
    $project_id = db_pdo_get_project_id();
    
    $sets = array();
    $params = array('id' => $id, 'project_id' => $project_id);
    
    foreach (array('title', 'description', 'assigned_to', 'priority') as $field) {
        if (isset($data[$field])) {
            $sets[] = "$field = :$field";
            $params[$field] = $data[$field];
        }
    }
    foreach (array('due_date', 'parent_id') as $field) {
        if (array_key_exists($field, $data)) {
            $sets[] = "$field = :$field";
            $params[$field] = $data[$field] !== '' && $data[$field] !== null ? $data[$field] : null;
        }
    }

    if (isset($data['status'])) {
        $sets[] = "status = :status";
        $params['status'] = $data['status'];
        if ($data['status'] === 'COMPLETED') {
            $sets[] = "completed_at = NOW()";
        } else {
            $sets[] = "completed_at = NULL";
        }
    }
    
    $sets[] = "updated_at = NOW()";
    
    if (empty($sets)) {
        return db_pdo_get_todo_by_id($id);
    }
    
    $sql = "UPDATE todos SET " . implode(', ', $sets) . " WHERE id = :id AND project_id = :project_id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

function db_pdo_delete_todo($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM todos WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== ON-CALL FUNCTIONS ====================
 */

function db_pdo_get_on_call_team() {
    $project_id = db_pdo_get_project_id();
    $sql = "
        SELECT u.*
        FROM on_call_team o
        JOIN users u ON o.user_id = u.id
        WHERE o.project_id = :project_id
        ORDER BY u.name
    ";
    return db_pdo_fetchAll($sql, array('project_id' => $project_id));
}

function db_pdo_set_on_call_team($teamUserIds) {
    $project_id = db_pdo_get_project_id();
    
    // Clear existing
    $sql = "DELETE FROM on_call_team WHERE project_id = :project_id";
    db_pdo_query($sql, array('project_id' => $project_id));
    
    // Insert new
    foreach ($teamUserIds as $userId) {
        $sql = "INSERT INTO on_call_team (project_id, user_id) VALUES (:project_id, :user_id)";
        db_pdo_query($sql, array('project_id' => $project_id, 'user_id' => $userId));
    }
    
    return true;
}

function db_pdo_get_on_call_assignments_for_month($year, $month) {
    $project_id = db_pdo_get_project_id();
    $prefix = sprintf('%s-%02d-', $year, $month);
    
    $sql = "
        SELECT oc.*, u.name, u.email
        FROM on_call oc
        JOIN users u ON oc.user_id = u.id
        WHERE oc.project_id = :project_id
        AND oc.date::text LIKE :prefix
        ORDER BY oc.date
    ";
    return db_pdo_fetchAll($sql, array('project_id' => $project_id, 'prefix' => $prefix . '%'));
}

function db_pdo_get_on_call_assignments_for_range($startDate, $endDate) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT oc.*, u.name, u.email
        FROM on_call oc
        JOIN users u ON oc.user_id = u.id
        WHERE oc.project_id = :project_id
        AND oc.date >= :start_date
        AND oc.date <= :end_date
        ORDER BY oc.date
    ";
    return db_pdo_fetchAll($sql, array(
        'project_id' => $project_id,
        'start_date' => $startDate,
        'end_date' => $endDate
    ));
}

function db_pdo_get_on_call_assignment($date) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM on_call WHERE date = :date AND project_id = :project_id";
    return db_pdo_fetch($sql, array('date' => $date, 'project_id' => $project_id));
}

function db_pdo_set_on_call_assignment($date, $userId) {
    $project_id = db_pdo_get_project_id();
    
    // Check if exists
    $existing = db_pdo_get_on_call_assignment($date);
    
    if ($existing) {
        $sql = "UPDATE on_call SET user_id = :user_id WHERE date = :date AND project_id = :project_id RETURNING *";
        return db_pdo_fetch($sql, array('user_id' => $userId, 'date' => $date, 'project_id' => $project_id));
    } else {
        $sql = "INSERT INTO on_call (date, user_id, project_id) VALUES (:date, :user_id, :project_id) RETURNING *";
        return db_pdo_insert($sql, array('date' => $date, 'user_id' => $userId, 'project_id' => $project_id));
    }
}

function db_pdo_remove_on_call_assignment($date) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM on_call WHERE date = :date AND project_id = :project_id";
    db_pdo_query($sql, array('date' => $date, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== HOLIDAYS FUNCTIONS ====================
 */

function db_pdo_get_holidays() {
    $project_id = db_pdo_get_project_id();
    
    $sql = "SELECT * FROM holidays WHERE (project_id = :project_id OR project_id IS NULL) ORDER BY date";
    return db_pdo_fetchAll($sql, array('project_id' => $project_id));
}

function db_pdo_get_holiday($date) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM holidays WHERE date = :date AND (project_id = :project_id OR project_id IS NULL)";
    return db_pdo_fetch($sql, array('date' => $date, 'project_id' => $project_id));
}

function db_pdo_save_holiday($date, $name, $isGlobal = false, $isHalfDay = false) {
    $isGlobal = $isGlobal ? 1 : 0;
    // PDO boolean false'u "" olarak gonderir; PostgreSQL bunu reddeder.
    // 0/1 integer + CAST ile gonder.
    $isHalfDay = $isHalfDay ? 1 : 0;
    if ($isGlobal) {
        $project_id = null;
    } else {
        $project_id = db_pdo_get_project_id();
    }
    
    // Check if exists
    $existing = db_pdo_get_holiday($date);
    
    if ($existing) {
        $sql = "UPDATE holidays SET name = :name, is_global = CAST(:is_global AS boolean), is_half_day = CAST(:is_half_day AS boolean) WHERE date = :date AND project_id = :project_id RETURNING *";
        return db_pdo_fetch($sql, array('name' => $name, 'is_global' => $isGlobal, 'is_half_day' => $isHalfDay, 'date' => $date, 'project_id' => $project_id));
    } else {
        $sql = "INSERT INTO holidays (date, name, project_id, is_global, is_half_day) VALUES (:date, :name, :project_id, CAST(:is_global AS boolean), CAST(:is_half_day AS boolean)) RETURNING *";
        return db_pdo_insert($sql, array('date' => $date, 'name' => $name, 'project_id' => $project_id, 'is_global' => $isGlobal, 'is_half_day' => $isHalfDay));
    }
}

function db_pdo_delete_holiday($date) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM holidays WHERE date = :date AND project_id = :project_id";
    db_pdo_query($sql, array('date' => $date, 'project_id' => $project_id));
    return true;
}

/**
 * Tatil kaydini gunceller. Tarih degisebilir.
 * Donus: guncellenen kayit veya hata durumunda false.
 */
function db_pdo_update_holiday($originalDate, $newDate, $name, $isHalfDay = false) {
    $project_id = db_pdo_get_project_id();
    $isHalfDay = $isHalfDay ? 1 : 0;

    $existing = db_pdo_get_holiday($originalDate);
    if (!$existing) {
        return false;
    }

    // Tarih degisiyorsa hedef tarihte cakisma olmamali
    if ($newDate !== $originalDate) {
        $target = db_pdo_get_holiday($newDate);
        if ($target) {
            return false;
        }
    }

    $sql = "UPDATE holidays
            SET date = :new_date, name = :name, is_half_day = CAST(:is_half_day AS boolean)
            WHERE date = :original_date AND project_id = :project_id
            RETURNING *";
    return db_pdo_fetch($sql, array(
        'new_date' => $newDate,
        'name' => $name,
        'is_half_day' => $isHalfDay,
        'original_date' => $originalDate,
        'project_id' => $project_id
    ));
}

/**
 * ==================== JIRA TASKS FUNCTIONS ====================
 */

function db_pdo_get_jira_tasks($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT j.*, u.name as assigned_name
        FROM jira_tasks j
        LEFT JOIN users u ON j.assigned_to = u.id
        WHERE j.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['search'])) {
        $sql .= " AND (LOWER(j.title) LIKE LOWER(:search) OR LOWER(j.jira_link) LIKE LOWER(:search))";
        $params['search'] = '%' . $filters['search'] . '%';
    }
    if (!empty($filters['priority'])) {
        $sql .= " AND j.priority = :priority";
        $params['priority'] = $filters['priority'];
    }
    if (!empty($filters['status'])) {
        $sql .= " AND j.status = :status";
        $params['status'] = $filters['status'];
    }
    if (isset($filters['assigned_empty']) && $filters['assigned_empty']) {
        $sql .= " AND (j.assigned_to IS NULL OR j.assigned_to = '')";
    }
    if (isset($filters['assigned_not_empty']) && $filters['assigned_not_empty']) {
        $sql .= " AND j.assigned_to IS NOT NULL AND j.assigned_to != ''";
    }
    
    $sql .= " ORDER BY 
        CASE j.priority WHEN 'HIGH' THEN 0 WHEN 'NORMAL' THEN 1 WHEN 'LOW' THEN 2 END,
        j.created_at DESC
    ";
    
    return db_pdo_fetchAll($sql, $params);
}

function db_pdo_get_jira_task_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM jira_tasks WHERE id = :id AND project_id = :project_id";
    return db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
}

function db_pdo_save_jira_task($data) {
    $project_id = db_pdo_get_project_id();
    $id = $data['id'];

    // Legacy status values -> v2 schema values
    if (isset($data['status'])) {
        if ($data['status'] === 'ASSIGNED') $data['status'] = 'IN_PROGRESS';
        if ($data['status'] === 'DONE') $data['status'] = 'COMPLETED';
    }

    $sets = array('project_id = :project_id');
    $params = array('id' => $id, 'project_id' => $project_id);
    
    foreach (array('jira_link', 'title', 'priority', 'status') as $field) {
        if (isset($data[$field])) {
            $sets[] = "$field = :$field";
            $params[$field] = $data[$field];
        }
    }
    if (array_key_exists('assigned_to', $data)) {
        $sets[] = "assigned_to = :assigned_to";
        $params['assigned_to'] = $data['assigned_to'] !== '' && $data['assigned_to'] !== null ? $data['assigned_to'] : null;
    }
    if (isset($data['assigned_at'])) {
        $sets[] = "assigned_at = :assigned_at";
        $params['assigned_at'] = $data['assigned_at'] !== '' ? $data['assigned_at'] : null;
    }
    
    $sql = "UPDATE jira_tasks SET " . implode(', ', $sets) . " WHERE id = :id RETURNING *";
    $result = db_pdo_fetch($sql, $params);
    
    if (!$result) {
        // Insert new
        $sql = "
            INSERT INTO jira_tasks (id, project_id, jira_link, title, priority, assigned_to, assigned_at, status, created_by)
            VALUES (:id, :project_id, :jira_link, :title, :priority, :assigned_to, :assigned_at, :status, :created_by)
            RETURNING *
        ";
        $params['created_by'] = $data['created_by'];
        if (!isset($params['assigned_to']) || $params['assigned_to'] === '') {
            $params['assigned_to'] = null;
        }
        if (!isset($params['assigned_at'])) {
            $params['assigned_at'] = null;
        }
        return db_pdo_fetch($sql, $params);
    }
    
    return $result;
}

function db_pdo_delete_jira_task($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM jira_tasks WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== EVALUATION PERIODS FUNCTIONS ====================
 */

function db_pdo_get_evaluation_periods() {
    $project_id = db_pdo_get_project_id();
    
    $sql = "SELECT * FROM evaluation_periods WHERE project_id = :project_id ORDER BY start_date DESC";
    return db_pdo_fetchAll($sql, array('project_id' => $project_id));
}

function db_pdo_get_evaluation_period_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM evaluation_periods WHERE id = :id AND project_id = :project_id";
    return db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
}

function db_pdo_create_evaluation_period($id, $name, $startDate, $endDate) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        INSERT INTO evaluation_periods (id, project_id, name, start_date, end_date)
        VALUES (:id, :project_id, :name, :start_date, :end_date)
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'name' => $name,
        'start_date' => $startDate,
        'end_date' => $endDate
    ));
}

function db_pdo_update_evaluation_period($id, $data) {
    $project_id = db_pdo_get_project_id();
    
    $sets = array();
    $params = array('id' => $id, 'project_id' => $project_id);
    
    if (isset($data['name'])) {
        $sets[] = "name = :name";
        $params['name'] = $data['name'];
    }
    if (isset($data['start_date'])) {
        $sets[] = "start_date = :start_date";
        $params['start_date'] = $data['start_date'];
    }
    if (isset($data['end_date'])) {
        $sets[] = "end_date = :end_date";
        $params['end_date'] = $data['end_date'];
    }
    
    if (empty($sets)) {
        return db_pdo_get_evaluation_period_by_id($id);
    }
    
    $sql = "UPDATE evaluation_periods SET " . implode(', ', $sets) . " WHERE id = :id AND project_id = :project_id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

function db_pdo_delete_evaluation_period($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM evaluation_periods WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== EVALUATION CRITERIA FUNCTIONS ====================
 */

function db_pdo_get_evaluation_criteria() {
    $project_id = db_pdo_get_project_id();
    
    $sql = "SELECT * FROM evaluation_criteria WHERE project_id = :project_id ORDER BY id";
    return db_pdo_fetchAll($sql, array('project_id' => $project_id));
}

function db_pdo_get_evaluation_criterion_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM evaluation_criteria WHERE id = :id AND project_id = :project_id";
    return db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
}

function db_pdo_create_evaluation_criterion($id, $name, $description = '', $weight = 0) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        INSERT INTO evaluation_criteria (id, project_id, name, description, weight)
        VALUES (:id, :project_id, :name, :description, :weight)
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'name' => $name,
        'description' => $description,
        'weight' => (int)$weight
    ));
}

function db_pdo_update_evaluation_criterion($id, $data) {
    $project_id = db_pdo_get_project_id();
    
    $sets = array();
    $params = array('id' => $id, 'project_id' => $project_id);
    
    if (isset($data['name'])) {
        $sets[] = "name = :name";
        $params['name'] = $data['name'];
    }
    if (isset($data['description'])) {
        $sets[] = "description = :description";
        $params['description'] = $data['description'];
    }
    if (isset($data['weight'])) {
        $sets[] = "weight = :weight";
        $params['weight'] = (int)$data['weight'];
    }
    
    if (empty($sets)) {
        return db_pdo_get_evaluation_criterion_by_id($id);
    }
    
    $sql = "UPDATE evaluation_criteria SET " . implode(', ', $sets) . " WHERE id = :id AND project_id = :project_id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

function db_pdo_delete_evaluation_criterion($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM evaluation_criteria WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== EVALUATIONS FUNCTIONS ====================
 */

function db_pdo_get_evaluations($filters = array()) {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        SELECT e.*, u.name AS user_name, u.email, p.name AS period_name
        FROM evaluations e
        JOIN users u ON e.user_id = u.id
        JOIN evaluation_periods p ON e.period_id = p.id
        WHERE e.project_id = :project_id
    ";
    $params = array('project_id' => $project_id);
    
    if (!empty($filters['user_id'])) {
        $sql .= " AND e.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['period_id'])) {
        $sql .= " AND e.period_id = :period_id";
        $params['period_id'] = $filters['period_id'];
    }
    if (!empty($filters['start_date'])) {
        $sql .= " AND e.evaluated_at >= :start_date";
        $params['start_date'] = $filters['start_date'] . ' 00:00:00';
    }
    if (!empty($filters['end_date'])) {
        $sql .= " AND e.evaluated_at <= :end_date";
        $params['end_date'] = $filters['end_date'] . ' 23:59:59';
    }
    
    $sql .= " ORDER BY e.evaluated_at DESC";
    
    return db_pdo_fetchAll($sql, $params);
}

function db_pdo_get_evaluation_by_id($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "SELECT * FROM evaluations WHERE id = :id AND project_id = :project_id";
    return db_pdo_fetch($sql, array('id' => $id, 'project_id' => $project_id));
}

function db_pdo_create_evaluation($id, $userId, $periodId, $scores, $notes = '') {
    $project_id = db_pdo_get_project_id();
    
    $sql = "
        INSERT INTO evaluations (id, project_id, user_id, period_id, scores, notes, evaluated_at)
        VALUES (:id, :project_id, :user_id, :period_id, :scores, :notes, NOW())
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'user_id' => $userId,
        'period_id' => $periodId,
        'scores' => json_encode($scores),
        'notes' => $notes
    ));
}

function db_pdo_update_evaluation($id, $data) {
    $project_id = db_pdo_get_project_id();
    
    $sets = array();
    $params = array('id' => $id, 'project_id' => $project_id);
    
    if (isset($data['scores'])) {
        $sets[] = "scores = :scores";
        $params['scores'] = json_encode($data['scores']);
    }
    if (isset($data['notes'])) {
        $sets[] = "notes = :notes";
        $params['notes'] = $data['notes'];
    }
    if (isset($data['evaluated_at'])) {
        $sets[] = "evaluated_at = :evaluated_at";
        $params['evaluated_at'] = $data['evaluated_at'];
    }
    
    if (empty($sets)) {
        return db_pdo_get_evaluation_by_id($id);
    }
    
    $sql = "UPDATE evaluations SET " . implode(', ', $sets) . " WHERE id = :id AND project_id = :project_id RETURNING *";
    return db_pdo_fetch($sql, $params);
}

function db_pdo_delete_evaluation($id) {
    $project_id = db_pdo_get_project_id();
    $sql = "DELETE FROM evaluations WHERE id = :id AND project_id = :project_id";
    db_pdo_query($sql, array('id' => $id, 'project_id' => $project_id));
    return true;
}

/**
 * ==================== REPORTS ====================
 */

function db_pdo_get_users_with_missing_status() {
    $project_id = db_pdo_get_project_id();
    
    // Get all active project members
    $users = db_pdo_get_project_users(true);
    
    // Get current and next week dates
    $today = new DateTime();
    $currentWeekStart = clone $today;
    $currentWeekStart->modify('monday this week');
    $nextWeekStart = clone $currentWeekStart;
    $nextWeekStart->modify('+7 days');
    
    $currentDates = array();
    $nextDates = array();
    
    for ($i = 0; $i < 5; $i++) {
        $d = clone $currentWeekStart;
        $d->modify("+$i days");
        $currentDates[] = $d->format('Y-m-d');
    }
    
    for ($i = 0; $i < 5; $i++) {
        $d = clone $nextWeekStart;
        $d->modify("+$i days");
        $nextDates[] = $d->format('Y-m-d');
    }
    
    $allTargetDates = array_merge($currentDates, $nextDates);
    
    // Get existing statuses
    $placeholders = implode(',', array_fill(0, count($allTargetDates), '?'));
    $sql = "
        SELECT DISTINCT user_id, date
        FROM daily_statuses
        WHERE project_id = ? AND date IN ($placeholders)
    ";
    $stmt = db_pdo_query($sql, array_merge(array($project_id), $allTargetDates));
    $existingStatuses = $stmt->fetchAll();
    
    $userStatusesMap = array();
    foreach ($existingStatuses as $status) {
        if (!isset($userStatusesMap[$status['user_id']])) {
            $userStatusesMap[$status['user_id']] = array();
        }
        $userStatusesMap[$status['user_id']][] = $status['date'];
    }
    
    $result = array();
    foreach ($users as $user) {
        $userStatuses = isset($userStatusesMap[$user['id']]) ? $userStatusesMap[$user['id']] : array();
        
        $missingDates = array();
        foreach ($allTargetDates as $date) {
            if (!in_array($date, $userStatuses)) {
                $missingDates[] = $date;
            }
        }
        
        if (!empty($missingDates)) {
            $result[] = array(
                'user' => $user,
                'missing_dates' => $missingDates
            );
        }
    }
    
    return $result;
}

function db_pdo_get_performance_report($periodId) {
    $project_id = db_pdo_get_project_id();
    
    // Get evaluations
    $evaluations = db_pdo_get_evaluations(array('period_id' => $periodId));
    
    // Get criteria
    $criteria = db_pdo_get_evaluation_criteria();
    
    // Get users
    $users = db_pdo_get_project_users(true);
    
    $userMap = array();
    foreach ($users as $u) {
        $userMap[$u['id']] = $u;
    }
    
    $result = array(
        'users' => array(),
        'criteria_avg' => array(),
        'summary' => array()
    );
    
    if (empty($evaluations) || empty($criteria)) {
        return $result;
    }
    
    // Calculate averages
    $criteriaTotals = array();
    $criteriaCounts = array();
    foreach ($criteria as $c) {
        $criteriaTotals[$c['id']] = 0;
        $criteriaCounts[$c['id']] = 0;
    }
    
    $ratingCounts = array(
        'Çok yetersiz' => 0,
        'Gelişime açık' => 0,
        'Beklentileri karşılıyor' => 0,
        'Beklentilerin üzerinde' => 0,
        'Üstün performans' => 0
    );
    
    $totalWeightedSum = 0;
    $evaluatedCount = 0;
    
    foreach ($evaluations as $e) {
        if (empty($e['scores'])) continue;
        
        $scores = is_string($e['scores']) ? json_decode($e['scores'], true) : $e['scores'];
        
        $evalResult = db_pdo_calculate_weighted_evaluation($scores, $criteria);
        $evaluatedCount++;

        if ($evalResult['weighted_avg'] !== null) {
            $totalWeightedSum += $evalResult['weighted_avg'];
            $ratingCounts[$evalResult['rating']]++;
        }
        
        $userEval = array(
            'user' => isset($userMap[$e['user_id']]) ? $userMap[$e['user_id']] : array(),
            'evaluation' => $e,
            'weighted_avg' => $evalResult['weighted_avg'],
            'raw_avg' => $evalResult['raw_avg'],
            'rating' => $evalResult['rating']
        );
        $result['users'][] = $userEval;
        
        foreach ($scores as $criterionId => $score) {
            if (isset($criteriaTotals[$criterionId])) {
                $criteriaTotals[$criterionId] += (int)$score;
                $criteriaCounts[$criterionId]++;
            }
        }
    }
    
    // Calculate criteria averages
    foreach ($criteria as $c) {
        if ($criteriaCounts[$c['id']] > 0) {
            $result['criteria_avg'][] = array(
                'criterion' => $c,
                'avg' => round($criteriaTotals[$c['id']] / $criteriaCounts[$c['id']], 2)
            );
        }
    }
    
    // Summary
    $result['summary'] = array(
        'total_evaluated' => $evaluatedCount,
        'average_weighted' => $evaluatedCount > 0 ? round($totalWeightedSum / $evaluatedCount, 2) : 0,
        'rating_distribution' => $ratingCounts
    );
    
    // Sort users by weighted avg
    usort($result['users'], function($a, $b) {
        if ($a['weighted_avg'] === null && $b['weighted_avg'] === null) return 0;
        if ($a['weighted_avg'] === null) return 1;
        if ($b['weighted_avg'] === null) return -1;
        return ($b['weighted_avg'] > $a['weighted_avg']) ? 1 : -1;
    });
    
    return $result;
}

/**
 * Calculate weighted evaluation (same logic as original)
 */
function db_pdo_calculate_weighted_evaluation($scores, $criteria) {
    if (empty($scores) || empty($criteria)) {
        return array('weighted_avg' => null, 'raw_avg' => null, 'rating' => '-');
    }
    
    $criteriaMap = array();
    foreach ($criteria as $c) {
        $criteriaMap[$c['id']] = $c;
    }
    
    $totalWeightedScore = 0;
    $totalWeight = 0;
    $rawSum = 0;
    $count = 0;
    
    foreach ($scores as $criterionId => $score) {
        $s = (int)$score;
        if ($s < 0) $s = 0;
        if ($s > 10) $s = 10;
        
        $rawSum += $s;
        $count++;
        
        $weight = isset($criteriaMap[$criterionId]['weight']) ? (int)$criteriaMap[$criterionId]['weight'] : 0;
        
        $totalWeightedScore += $s * $weight;
        $totalWeight += $weight;
    }
    
    $weightedAvg = $totalWeight > 0 ? round($totalWeightedScore / $totalWeight, 2) : null;
    $rawAvg = $count > 0 ? round($rawSum / $count, 2) : null;
    
    $rating = '';
    if ($weightedAvg !== null) {
        if ($weightedAvg <= 2) $rating = 'Çok yetersiz';
        elseif ($weightedAvg <= 4) $rating = 'Gelişime açık';
        elseif ($weightedAvg <= 6) $rating = 'Beklentileri karşılıyor';
        elseif ($weightedAvg <= 8) $rating = 'Beklentilerin üzerinde';
        else $rating = 'Üstün performans';
    }
    
    return array(
        'weighted_avg' => $weightedAvg,
        'raw_avg' => $rawAvg,
        'rating' => $rating
    );
}

// Initialize
function db_pdo_init() {
    // Check if database is initialized
    $pdo = db_pdo_connect();
    
    // Check if projects table exists
    try {
        $stmt = $pdo->query("SELECT COUNT(*) FROM projects LIMIT 1");
        return true;
    } catch (PDOException $e) {
        return false;
    }
}

/* ==================== SUPPORT REQUESTS (Destek & Talep) ==================== */

function db_pdo_normalize_support_request($row) {
    if (!$row) return $row;
    if (!isset($row['assignee_id']) || $row['assignee_id'] === null) $row['assignee_id'] = '';
    if (!isset($row['assignee_name']) || $row['assignee_name'] === null) $row['assignee_name'] = '';
    if (!isset($row['due_date']) || $row['due_date'] === null) $row['due_date'] = '';
    if (!isset($row['resolved_at']) || $row['resolved_at'] === null) $row['resolved_at'] = '';
    if (isset($row['comment_count'])) $row['comment_count'] = (int)$row['comment_count'];
    if (isset($row['attachment_count'])) $row['attachment_count'] = (int)$row['attachment_count'];
    return $row;
}

function _db_pdo_support_request_select_sql() {
    return "
        SELECT sr.*,
               ur.name AS reporter_name,
               ua.name AS assignee_name,
               (SELECT COUNT(*) FROM support_request_comments c
                 WHERE c.request_id = sr.id AND c.comment_type = 'COMMENT') AS comment_count,
               (SELECT COUNT(*) FROM support_request_attachments a
                 WHERE a.request_id = sr.id) AS attachment_count
        FROM support_requests sr
        JOIN users ur ON sr.reporter_id = ur.id
        LEFT JOIN users ua ON sr.assignee_id = ua.id
    ";
}

function db_pdo_get_support_requests($filters = array()) {
    // Global modul: proje filtresi yok.
    $sql = _db_pdo_support_request_select_sql() . " WHERE 1=1";
    $params = array();

    if (!empty($filters['status'])) {
        $sql .= " AND sr.status = :status";
        $params['status'] = $filters['status'];
    }
    if (!empty($filters['type'])) {
        $sql .= " AND sr.type = :type";
        $params['type'] = $filters['type'];
    }
    if (!empty($filters['priority'])) {
        $sql .= " AND sr.priority = :priority";
        $params['priority'] = $filters['priority'];
    }
    if (!empty($filters['module'])) {
        $sql .= " AND LOWER(sr.module) = LOWER(:module)";
        $params['module'] = $filters['module'];
    }
    if (!empty($filters['assignee_id'])) {
        if ($filters['assignee_id'] === '__none__') {
            $sql .= " AND sr.assignee_id IS NULL";
        } else {
            $sql .= " AND sr.assignee_id = :assignee_id";
            $params['assignee_id'] = $filters['assignee_id'];
        }
    }
    if (!empty($filters['open_only'])) {
        $sql .= " AND sr.status NOT IN ('DONE', 'REJECTED')";
    }
    if (!empty($filters['search'])) {
        $sql .= " AND LOWER(
            COALESCE(sr.title, '') || ' ' ||
            COALESCE(sr.module, '') || ' ' ||
            COALESCE(sr.description, '') || ' ' ||
            COALESCE(sr.steps_to_reproduce, '') || ' ' ||
            COALESCE(sr.expected_result, '') || ' ' ||
            COALESCE(sr.actual_result, '')
        ) LIKE LOWER(:search)";
        $params['search'] = '%' . $filters['search'] . '%';
    }

    $sql .= " ORDER BY
        CASE WHEN sr.status IN ('DONE', 'REJECTED') THEN 1 ELSE 0 END,
        CASE sr.priority WHEN 'CRITICAL' THEN 0 WHEN 'HIGH' THEN 1 WHEN 'NORMAL' THEN 2 ELSE 3 END,
        sr.updated_at DESC,
        sr.created_at DESC";

    $rows = db_pdo_fetchAll($sql, $params);
    foreach ($rows as &$row) {
        $row = db_pdo_normalize_support_request($row);
    }
    return $rows;
}

function db_pdo_get_support_request_by_id($id) {
    $sql = _db_pdo_support_request_select_sql() . " WHERE sr.id = :id";
    $row = db_pdo_fetch($sql, array('id' => $id));
    return db_pdo_normalize_support_request($row);
}

function db_pdo_get_support_request_counts() {
    $sql = "
        SELECT
            COUNT(*) AS total,
            SUM(CASE WHEN status NOT IN ('DONE', 'REJECTED') THEN 1 ELSE 0 END) AS open_count,
            SUM(CASE WHEN status = 'NEW' THEN 1 ELSE 0 END) AS new_count,
            SUM(CASE WHEN status = 'TRIAGED' THEN 1 ELSE 0 END) AS triaged_count,
            SUM(CASE WHEN status = 'PLANNED' THEN 1 ELSE 0 END) AS planned_count,
            SUM(CASE WHEN status = 'IN_PROGRESS' THEN 1 ELSE 0 END) AS in_progress_count,
            SUM(CASE WHEN status = 'IN_TEST' THEN 1 ELSE 0 END) AS in_test_count,
            SUM(CASE WHEN status = 'DONE' THEN 1 ELSE 0 END) AS done_count,
            SUM(CASE WHEN status = 'REJECTED' THEN 1 ELSE 0 END) AS rejected_count,
            SUM(CASE WHEN status NOT IN ('DONE', 'REJECTED') AND priority = 'CRITICAL' THEN 1 ELSE 0 END) AS critical_count
        FROM support_requests
    ";
    $row = db_pdo_fetch($sql);
    $keys = array('total', 'open_count', 'new_count', 'triaged_count', 'planned_count', 'in_progress_count', 'in_test_count', 'done_count', 'rejected_count', 'critical_count');
    $result = array();
    foreach ($keys as $key) {
        $result[$key] = ($row && isset($row[$key]) && $row[$key] !== null) ? (int)$row[$key] : 0;
    }
    return $result;
}

function db_pdo_get_support_request_modules() {
    $rows = db_pdo_fetchAll(
        "SELECT DISTINCT module FROM support_requests WHERE module <> '' ORDER BY module"
    );
    $modules = array();
    foreach ($rows as $row) {
        if (isset($row['module']) && $row['module'] !== '') $modules[] = $row['module'];
    }
    return $modules;
}

function db_pdo_create_support_request($id, $data) {
    // Global modul: project_id opsiyonel (aktif proje varsa bilgi olarak saklanir).
    $project_id = isset($data['project_id']) && $data['project_id'] !== '' ? (int)$data['project_id'] : null;
    if ($project_id === null) {
        try { $project_id = db_pdo_get_project_id(); } catch (Exception $e) { $project_id = null; }
    }

    $type = isset($data['type']) && in_array($data['type'], array('BUG', 'FEATURE', 'IMPROVEMENT', 'SUPPORT'), true) ? $data['type'] : 'BUG';
    $environment = isset($data['environment']) && in_array($data['environment'], array('TEST', 'PROD', 'LOCAL'), true) ? $data['environment'] : 'TEST';
    $priority = isset($data['priority']) && in_array($data['priority'], array('LOW', 'NORMAL', 'HIGH', 'CRITICAL'), true) ? $data['priority'] : 'NORMAL';
    $assigneeId = !empty($data['assignee_id']) ? $data['assignee_id'] : null;
    $dueDate = !empty($data['due_date']) ? $data['due_date'] : null;

    $sql = "
        INSERT INTO support_requests (
            id, project_id, type, title, module, environment, priority, status,
            description, steps_to_reproduce, expected_result, actual_result,
            business_rules, acceptance_criteria, related_files,
            reporter_id, assignee_id, due_date, reference_link
        ) VALUES (
            :id, :project_id, :type, :title, :module, :environment, :priority, 'NEW',
            :description, :steps_to_reproduce, :expected_result, :actual_result,
            :business_rules, :acceptance_criteria, :related_files,
            :reporter_id, :assignee_id, :due_date, :reference_link
        ) RETURNING id
    ";
    db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'type' => $type,
        'title' => isset($data['title']) ? $data['title'] : '',
        'module' => isset($data['module']) ? $data['module'] : '',
        'environment' => $environment,
        'priority' => $priority,
        'description' => isset($data['description']) ? $data['description'] : '',
        'steps_to_reproduce' => isset($data['steps_to_reproduce']) ? $data['steps_to_reproduce'] : '',
        'expected_result' => isset($data['expected_result']) ? $data['expected_result'] : '',
        'actual_result' => isset($data['actual_result']) ? $data['actual_result'] : '',
        'business_rules' => isset($data['business_rules']) ? $data['business_rules'] : '',
        'acceptance_criteria' => isset($data['acceptance_criteria']) ? $data['acceptance_criteria'] : '',
        'related_files' => isset($data['related_files']) ? $data['related_files'] : '',
        'reporter_id' => $data['reporter_id'],
        'assignee_id' => $assigneeId,
        'due_date' => $dueDate,
        'reference_link' => isset($data['reference_link']) ? $data['reference_link'] : ''
    ));

    return db_pdo_get_support_request_by_id($id);
}

function db_pdo_update_support_request($id, $data) {
    $sets = array();
    $params = array('id' => $id);

    $textFields = array(
        'type', 'title', 'module', 'environment', 'priority', 'status',
        'description', 'steps_to_reproduce', 'expected_result', 'actual_result',
        'business_rules', 'acceptance_criteria', 'related_files',
        'reference_link', 'resolution_note'
    );
    foreach ($textFields as $field) {
        if (array_key_exists($field, $data)) {
            $sets[] = "$field = :$field";
            $params[$field] = $data[$field];
        }
    }

    if (isset($data['status'])) {
        if (in_array($data['status'], array('DONE', 'REJECTED'), true)) {
            $sets[] = "resolved_at = NOW()";
        } else {
            $sets[] = "resolved_at = NULL";
        }
    }

    foreach (array('assignee_id', 'due_date') as $field) {
        if (array_key_exists($field, $data)) {
            $sets[] = "$field = :$field";
            $params[$field] = ($data[$field] !== '' && $data[$field] !== null) ? $data[$field] : null;
        }
    }

    if (empty($sets)) {
        db_pdo_query(
            "UPDATE support_requests SET updated_at = NOW() WHERE id = :id",
            array('id' => $id)
        );
        return db_pdo_get_support_request_by_id($id);
    }

    $sets[] = "updated_at = NOW()";
    $sql = "UPDATE support_requests SET " . implode(', ', $sets) . " WHERE id = :id RETURNING id";
    db_pdo_fetch($sql, $params);

    return db_pdo_get_support_request_by_id($id);
}

function db_pdo_delete_support_request($id) {
    db_pdo_query(
        "DELETE FROM support_requests WHERE id = :id",
        array('id' => $id)
    );
    return true;
}

function db_pdo_add_support_request_comment($id, $requestId, $userId, $comment, $commentType = 'COMMENT') {
    // Global: project_id talebin kaydindan alinir (yoksa NULL).
    $project_id = null;
    $req = db_pdo_fetch("SELECT project_id FROM support_requests WHERE id = :id", array('id' => $requestId));
    if ($req && isset($req['project_id']) && $req['project_id'] !== null) $project_id = (int)$req['project_id'];

    if (!in_array($commentType, array('COMMENT', 'CREATED', 'STATUS', 'ASSIGNEE', 'PRIORITY', 'DUE_DATE'), true)) {
        $commentType = 'COMMENT';
    }
    $sql = "
        INSERT INTO support_request_comments (id, project_id, request_id, user_id, comment_type, comment)
        VALUES (:id, :project_id, :request_id, :user_id, :comment_type, :comment)
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'request_id' => $requestId,
        'user_id' => $userId,
        'comment_type' => $commentType,
        'comment' => $comment
    ));
}

function db_pdo_get_support_request_comments($requestId) {
    $sql = "
        SELECT c.*, u.name AS user_name
        FROM support_request_comments c
        JOIN users u ON c.user_id = u.id
        WHERE c.request_id = :request_id
        ORDER BY c.created_at ASC, c.id ASC
    ";
    return db_pdo_fetchAll($sql, array('request_id' => $requestId));
}

function db_pdo_get_support_request_attachments($requestId) {
    $sql = "
        SELECT a.*, u.name AS uploaded_by_name
        FROM support_request_attachments a
        LEFT JOIN users u ON a.uploaded_by = u.id
        WHERE a.request_id = :request_id
        ORDER BY a.created_at ASC, a.id ASC
    ";
    $rows = db_pdo_fetchAll($sql, array('request_id' => $requestId));
    foreach ($rows as &$row) {
        if (isset($row['file_size'])) $row['file_size'] = (int)$row['file_size'];
    }
    return $rows;
}

function db_pdo_get_support_attachment_by_id($id) {
    $sql = "
        SELECT a.*, u.name AS uploaded_by_name
        FROM support_request_attachments a
        LEFT JOIN users u ON a.uploaded_by = u.id
        WHERE a.id = :id
    ";
    return db_pdo_fetch($sql, array('id' => $id));
}

function db_pdo_create_support_attachment($id, $requestId, $fileName, $filePath, $mimeType, $fileSize, $uploadedBy) {
    $project_id = null;
    $req = db_pdo_fetch("SELECT project_id FROM support_requests WHERE id = :id", array('id' => $requestId));
    if ($req && isset($req['project_id']) && $req['project_id'] !== null) $project_id = (int)$req['project_id'];

    $sql = "
        INSERT INTO support_request_attachments (
            id, project_id, request_id, file_name, file_path, mime_type, file_size, uploaded_by
        ) VALUES (
            :id, :project_id, :request_id, :file_name, :file_path, :mime_type, :file_size, :uploaded_by
        ) RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'id' => $id,
        'project_id' => $project_id,
        'request_id' => $requestId,
        'file_name' => $fileName,
        'file_path' => $filePath,
        'mime_type' => $mimeType,
        'file_size' => (int)$fileSize,
        'uploaded_by' => $uploadedBy
    ));
}

function db_pdo_delete_support_attachment($id) {
    db_pdo_query(
        "DELETE FROM support_request_attachments WHERE id = :id",
        array('id' => $id)
    );
    return true;
}

/**
 * ==================== LOGIN LOGS ====================
 */

function db_pdo_insert_login_log($data) {
    $sql = "
        INSERT INTO login_logs (user_id, user_name, email, ip_address, user_agent, success, created_at)
        VALUES (:user_id, :user_name, :email, :ip_address, :user_agent, :success, NOW())
        RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'user_id' => !empty($data['user_id']) ? $data['user_id'] : null,
        'user_name' => isset($data['user_name']) ? $data['user_name'] : '',
        'email' => isset($data['email']) ? $data['email'] : '',
        'ip_address' => isset($data['ip_address']) ? $data['ip_address'] : '',
        'user_agent' => isset($data['user_agent']) ? $data['user_agent'] : '',
        'success' => !empty($data['success']) ? true : false,
    ));
}

function db_pdo_get_login_logs($filters = array()) {
    $params = array();
    $where = array('1=1');

    if (!empty($filters['user_id'])) {
        $where[] = "l.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['user_ids']) && is_array($filters['user_ids'])) {
        $ids = array_values(array_filter($filters['user_ids'], function ($v) { return $v !== null && $v !== ''; }));
        if (!empty($ids)) {
            $placeholders = array();
            foreach ($ids as $i => $id) {
                $key = 'uid' . $i;
                $placeholders[] = ':' . $key;
                $params[$key] = $id;
            }
            $where[] = "l.user_id IN (" . implode(', ', $placeholders) . ")";
        } else {
            $where[] = "1=0";
        }
    }
    if (!empty($filters['date_from'])) {
        $where[] = "l.created_at >= :date_from";
        $params['date_from'] = $filters['date_from'] . ' 00:00:00';
    }
    if (!empty($filters['date_to'])) {
        $where[] = "l.created_at <= :date_to";
        $params['date_to'] = $filters['date_to'] . ' 23:59:59';
    }

    $limit = isset($filters['limit']) ? (int)$filters['limit'] : 200;
    if ($limit <= 0) $limit = 200;
    if ($limit > 1000) $limit = 1000;
    $offset = isset($filters['offset']) ? (int)$filters['offset'] : 0;
    if ($offset < 0) $offset = 0;

    $sql = "
        SELECT l.id, l.user_id, l.user_name, l.email, l.ip_address, l.user_agent, l.success, l.created_at,
               u.name AS current_user_name
        FROM login_logs l
        LEFT JOIN users u ON u.id = l.user_id
        WHERE " . implode(' AND ', $where) . "
        ORDER BY l.created_at DESC, l.id DESC
        LIMIT " . $limit . " OFFSET " . $offset . "
    ";

    return db_pdo_fetchAll($sql, $params);
}

/**
 * ==================== ACTIVITY LOGS ====================
 */

function db_pdo_insert_activity_log($data) {
    $sql = "
        INSERT INTO activity_logs (
            project_id, user_id, user_name, user_email, user_role, ip_address,
            method, path, action, entity_type, entity_id, details, user_agent, created_at
        ) VALUES (
            :project_id, :user_id, :user_name, :user_email, :user_role, :ip_address,
            :method, :path, :action, :entity_type, :entity_id, :details, :user_agent, NOW()
        ) RETURNING *
    ";
    return db_pdo_fetch($sql, array(
        'project_id' => !empty($data['project_id']) ? (int)$data['project_id'] : null,
        'user_id' => !empty($data['user_id']) ? $data['user_id'] : null,
        'user_name' => isset($data['user_name']) ? $data['user_name'] : '',
        'user_email' => isset($data['user_email']) ? $data['user_email'] : '',
        'user_role' => isset($data['user_role']) ? $data['user_role'] : '',
        'ip_address' => isset($data['ip_address']) ? $data['ip_address'] : '',
        'method' => isset($data['method']) ? $data['method'] : '',
        'path' => isset($data['path']) ? $data['path'] : '',
        'action' => isset($data['action']) ? $data['action'] : '',
        'entity_type' => isset($data['entity_type']) ? $data['entity_type'] : '',
        'entity_id' => isset($data['entity_id']) ? $data['entity_id'] : '',
        'details' => isset($data['details']) ? $data['details'] : '',
        'user_agent' => isset($data['user_agent']) ? $data['user_agent'] : '',
    ));
}

function db_pdo_get_activity_logs($filters = array()) {
    $params = array();
    $where = array('1=1');

    if (!empty($filters['user_id'])) {
        $where[] = "a.user_id = :user_id";
        $params['user_id'] = $filters['user_id'];
    }
    if (!empty($filters['user_ids']) && is_array($filters['user_ids'])) {
        $ids = array_values(array_filter($filters['user_ids'], function ($v) { return $v !== null && $v !== ''; }));
        if (!empty($ids)) {
            $placeholders = array();
            foreach ($ids as $i => $id) {
                $key = 'uid' . $i;
                $placeholders[] = ':' . $key;
                $params[$key] = $id;
            }
            $where[] = "a.user_id IN (" . implode(', ', $placeholders) . ")";
        } else {
            $where[] = "1=0";
        }
    }
    if (!empty($filters['project_id'])) {
        $where[] = "a.project_id = :project_id";
        $params['project_id'] = (int)$filters['project_id'];
    }
    if (!empty($filters['action'])) {
        $where[] = "a.action = :action";
        $params['action'] = $filters['action'];
    }
    if (!empty($filters['entity_type'])) {
        $where[] = "a.entity_type = :entity_type";
        $params['entity_type'] = $filters['entity_type'];
    }
    if (!empty($filters['q'])) {
        $where[] = "(a.action ILIKE :q OR a.path ILIKE :q OR a.details ILIKE :q OR a.user_name ILIKE :q OR a.user_email ILIKE :q)";
        $params['q'] = '%' . $filters['q'] . '%';
    }
    if (!empty($filters['date_from'])) {
        $where[] = "a.created_at >= :date_from";
        $params['date_from'] = $filters['date_from'] . ' 00:00:00';
    }
    if (!empty($filters['date_to'])) {
        $where[] = "a.created_at <= :date_to";
        $params['date_to'] = $filters['date_to'] . ' 23:59:59';
    }

    $limit = isset($filters['limit']) ? (int)$filters['limit'] : 200;
    if ($limit <= 0) $limit = 200;
    if ($limit > 1000) $limit = 1000;
    $offset = isset($filters['offset']) ? (int)$filters['offset'] : 0;
    if ($offset < 0) $offset = 0;

    $sql = "
        SELECT a.*, p.name AS project_name
        FROM activity_logs a
        LEFT JOIN projects p ON p.id = a.project_id
        WHERE " . implode(' AND ', $where) . "
        ORDER BY a.created_at DESC, a.id DESC
        LIMIT " . $limit . " OFFSET " . $offset . "
    ";

    return db_pdo_fetchAll($sql, $params);
}
