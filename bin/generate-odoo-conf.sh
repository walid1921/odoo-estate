#!/usr/bin/env bash

set -e

# Default values if environment variables are not set
DB_HOST=${DB_HOST:-127.0.0.1}
DB_NAME=${DB_NAME:-odoo-enterprise-platform-project}
DB_PASSWORD=${DB_PASSWORD:-}
DB_PORT=${DB_PORT:-5432}
DB_USER=${DB_USER:-root}

SMTP_SERVER=${SMTP_SERVER:-mailpit}

cat > ./odoo.conf << EOF
[options]
addons_path = ./addons/community,./addons/enterprise,./addons/custom
admin_passwd = admin
db_app_name = odoo-{pid}
db_host = ${DB_HOST}
db_name = ${DB_NAME}
db_password = ${DB_PASSWORD}
db_port = ${DB_PORT}
db_user = ${DB_USER}
http_enable = True
http_interface = 0.0.0.0
http_port = 8069
list_db = True
smtp_port = 1025
smtp_server = ${SMTP_SERVER}
smtp_ssl = False
EOF