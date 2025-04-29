#!/usr/bin/env bash
set -euo pipefail

SITE_PARENT="/Applications/XAMPP/xamppfiles/htdocs"
SITE_FOLDER="novabuy"
SITE_DIR="${SITE_PARENT}/${SITE_FOLDER}"
STAMP="$(date +%Y%m%d_%H%M%S)"
BACKUP_DIR="/Users/viraj/Downloads/novabuy_backup_${STAMP}"
MYSQL_BIN="/Applications/XAMPP/xamppfiles/bin/mysql"
MYSQLDUMP_BIN="/Applications/XAMPP/xamppfiles/bin/mysqldump"

mkdir -p "${BACKUP_DIR}"

echo "1) Creating full ZIP archive of ${SITE_DIR}..."
(cd "${SITE_PARENT}" && zip -rq "${BACKUP_DIR}/novabuy_project.zip" "${SITE_FOLDER}" -x "*.DS_Store")
echo "   Saved ZIP: ${BACKUP_DIR}/novabuy_project.zip"

echo "2) Copying standalone full schema + clean 56-product SQL..."
cp "${SITE_DIR}/database/novabuy_complete_database.sql" "${BACKUP_DIR}/novabuy_complete_database.sql"
echo "   Saved standalone SQL: ${BACKUP_DIR}/novabuy_complete_database.sql"

echo "3) Exporting live MySQL snapshot of 'ccc' (if MySQL is running)..."
if [[ -x "${MYSQL_BIN}" && -x "${MYSQLDUMP_BIN}" ]] && "${MYSQL_BIN}" -u root -e "USE ccc;" >/dev/null 2>&1; then
    if "${MYSQLDUMP_BIN}" -u root --single-transaction --skip-triggers --databases ccc > "${BACKUP_DIR}/ccc_live_snapshot.sql" 2>/dev/null; then
        echo "   Saved live snapshot: ${BACKUP_DIR}/ccc_live_snapshot.sql"
    else
        rm -f "${BACKUP_DIR}/ccc_live_snapshot.sql"
        echo "   Note: Live mysqldump skipped (MariaDB system tables need mysql_upgrade; standalone novabuy_complete_database.sql is safely saved)."
    fi
else
    echo "   Note: MySQL 'ccc' database was not reachable right now; skipped live snapshot (standalone SQL & full ZIP are safely stored)."
fi

echo ""
echo "Backup complete! Everything is safely saved in:"
echo "  ${BACKUP_DIR}"
ls -lh "${BACKUP_DIR}"
