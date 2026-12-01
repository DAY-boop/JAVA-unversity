#!/usr/bin/env bash
# MySQL 定时备份脚本（Linux），可加入 crontab：
# 0 2 * * * /opt/university/deploy/backup-mysql.sh >> /var/log/university-backup.log 2>&1
set -e
DB_NAME="${DB_NAME:-university}"
DB_USER="${DB_USER:-root}"
DB_PASSWORD="${DB_PASSWORD:-root123}"
OUT_DIR="${OUT_DIR:-/data/backup/university}"
mkdir -p "$OUT_DIR"
STAMP="$(date +%Y%m%d-%H%M%S)"
FILE="$OUT_DIR/$DB_NAME-$STAMP.sql"
mysqldump -u"$DB_USER" -p"$DB_PASSWORD" --single-transaction --default-character-set=utf8mb4 "$DB_NAME" > "$FILE"
gzip -f "$FILE"
echo "[OK] 备份完成：$FILE.gz"
# 仅保留最近 14 份
ls -1t "$OUT_DIR"/"$DB_NAME"-*.sql.gz 2>/dev/null | tail -n +15 | xargs -r rm -f
