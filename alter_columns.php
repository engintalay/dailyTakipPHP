<?php
require __DIR__ . '/config.php';
$pdo = new PDO('pgsql:host=' . DB_HOST . ';port=' . DB_PORT . ';dbname=' . DB_NAME, DB_USER, DB_PASS, array(PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION));

$alters = array(
    "ALTER TABLE users ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE project_members ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE coordinator_manager ALTER COLUMN coordinator_user_id TYPE VARCHAR(50)",
    "ALTER TABLE coordinator_manager ALTER COLUMN manager_user_id TYPE VARCHAR(50)",
    "ALTER TABLE daily_notes ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE daily_notes ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE daily_statuses ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE daily_statuses ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE attendances ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE attendances ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE todos ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE todos ALTER COLUMN parent_id TYPE VARCHAR(50)",
    "ALTER TABLE todos ALTER COLUMN creator_id TYPE VARCHAR(50)",
    "ALTER TABLE todos ALTER COLUMN assigned_to TYPE VARCHAR(50)",
    "ALTER TABLE on_call ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE on_call_team ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE jira_tasks ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE jira_tasks ALTER COLUMN assigned_to TYPE VARCHAR(50)",
    "ALTER TABLE jira_tasks ALTER COLUMN created_by TYPE VARCHAR(50)",
    "ALTER TABLE evaluation_periods ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE evaluations ALTER COLUMN id TYPE VARCHAR(50)",
    "ALTER TABLE evaluations ALTER COLUMN user_id TYPE VARCHAR(50)",
    "ALTER TABLE evaluations ALTER COLUMN period_id TYPE VARCHAR(50)",
);

foreach ($alters as $sql) {
    try {
        $pdo->exec($sql);
        echo "OK   $sql\n";
    } catch (PDOException $e) {
        echo "FAIL $sql : " . $e->getMessage() . "\n";
    }
}
echo "Done.\n";
