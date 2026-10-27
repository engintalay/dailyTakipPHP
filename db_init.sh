#!/bin/bash
# PostgreSQL Database Init Script for dailyTakip v2
# This script creates the database, user, and tables

# Configuration
DB_NAME="dailytakip"
DB_USER="dailytakip_user"
DB_PASS="tXlsgawUZZW754Os"
DB_HOST="127.0.0.1"
DB_PORT="5432"

echo "=== dailyTakip v2 - PostgreSQL Database Init Script ==="
echo ""

# Check if PostgreSQL is running
echo "1. Checking PostgreSQL status..."
if ! pg_isready -h $DB_HOST -p $DB_PORT > /dev/null 2>&1; then
    echo "ERROR: PostgreSQL is not running!"
    echo "Please start PostgreSQL with: sudo systemctl start postgresql"
    exit 1
fi
echo "   PostgreSQL is running."
echo ""

# Check if database exists
echo "2. Checking database '$DB_NAME'..."
DB_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='$DB_NAME'" 2>/dev/null)
if [ "$DB_EXISTS" = "1" ]; then
    echo "   Database '$DB_NAME' already exists."
    echo "   WARNING: This script will NOT drop the existing database."
    echo "   To reset, run: sudo -u postgres dropdb $DB_NAME"
else
    echo "   Database '$DB_NAME' does not exist. Creating..."
    sudo -u postgres createdb $DB_NAME
    echo "   Database created successfully."
fi
echo ""

# Check if user exists and grant privileges
echo "3. Checking user '$DB_USER'..."
USER_EXISTS=$(sudo -u postgres psql -tAc "SELECT 1 FROM pg_roles WHERE rolname='$DB_USER'" 2>/dev/null)
if [ "$USER_EXISTS" = "1" ]; then
    echo "   User '$DB_USER' already exists."
    echo "   Granting privileges on database '$DB_NAME'..."
    sudo -u postgres psql -d $DB_NAME -c "GRANT ALL PRIVILEGES ON DATABASE $DB_NAME TO $DB_USER;"
    sudo -u postgres psql -d $DB_NAME -c "GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO $DB_USER;"
    sudo -u postgres psql -d $DB_NAME -c "GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO $DB_USER;"
    echo "   Privileges granted."
else
    echo "   User '$DB_USER' does not exist. Creating..."
    sudo -u postgres createuser -P $DB_USER
    if [ $? -ne 0 ]; then
        echo "   ERROR: Failed to create user!"
        exit 1
    fi
    echo "   User created successfully."
fi
echo ""

# Set owner of database
echo "4. Setting database owner..."
sudo -u postgres psql -d $DB_NAME -c "ALTER DATABASE $DB_NAME OWNER TO $DB_USER;"
echo "   Database owner set to '$DB_USER'."
echo ""

# Run schema script
echo "5. Creating tables and indexes..."
echo "   Loading schema from schema_v2.sql..."
sudo -u postgres psql -d $DB_NAME -f schema_v2.sql

if [ $? -ne 0 ]; then
    echo "   ERROR: Failed to create tables!"
    echo "   Check for existing tables and drop them manually if needed."
    exit 1
fi
echo "   Tables and indexes created successfully."
echo ""

# Verify connection
echo "6. Verifying connection..."
PGPASSWORD=$DB_PASS psql -h $DB_HOST -p $DB_PORT -U $DB_USER -d $DB_NAME -c "SELECT version();"
if [ $? -ne 0 ]; then
    echo "   WARNING: Connection verification failed!"
else
    echo "   Connection successful!"
fi
echo ""

echo "=== Database initialization completed! ==="
echo ""
echo "Next steps:"
echo "1. Update config.php with PostgreSQL settings:"
echo "   define('DB_TYPE', 'pgsql');"
echo "   define('DB_HOST', '$DB_HOST');"
echo "   define('DB_PORT', '$DB_PORT');"
echo "   define('DB_NAME', '$DB_NAME');"
echo "   define('DB_USER', '$DB_USER');"
echo "   define('DB_PASS', '$DB_PASS');"
echo ""
echo "2. Update includes/db.php to use PDO layer:"
echo "   - Comment out existing JSON-based functions"
echo "   - Include db_pdo.php instead"
echo ""
echo "3. Run migration script to import existing data from JSON files"
