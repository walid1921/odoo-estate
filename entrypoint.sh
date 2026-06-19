#!/usr/bin/env bash

set -e

DB_HOST="${DB_HOST:-db}"
DB_PORT="${DB_PORT:-5432}"
DB_USER="${DB_USER:-odoo}"
DB_PASSWORD="${DB_PASSWORD:-odoo}"
DB_NAME="${DB_NAME:-odoo}"
ODOO_ADMIN_PASSWORD="${ODOO_ADMIN_PASSWORD:-admin}"
ODOO_EXTRA_ARGS="${ODOO_EXTRA_ARGS:-}"

echo "Generating odoo.conf from environment variables..."
./bin/generate-odoo-conf.sh

echo "Waiting for PostgreSQL to be ready..."
pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER"
while ! pg_isready -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" > /dev/null 2>&1; do
    sleep 1
done
echo "PostgreSQL is ready!"

# Check if Odoo tables exist in the database
ODOO_INITIALIZED=$(PGPASSWORD="$DB_PASSWORD" psql -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$DB_NAME" -tAc "SELECT 1 FROM information_schema.tables WHERE table_name='ir_module_module' LIMIT 1" 2>/dev/null || echo "0")

if [ "$ODOO_INITIALIZED" = "1" ]; then
    echo "Odoo database is initialized. Starting Odoo..."
    exec python odoo-bin -c odoo.conf $ODOO_EXTRA_ARGS
else
    echo "Odoo database not initialized. Initializing with base module..."
    python odoo-bin db -c odoo.conf init "$DB_NAME" --force --language de_DE --country de --password "$ODOO_ADMIN_PASSWORD"
    exec python odoo-bin -c odoo.conf $ODOO_EXTRA_ARGS
fi