#!/usr/bin/env bash
# 校园二手教材交易系统 健康检查（Linux）
# 用法：./healthcheck.sh [BASE_URL]
set -e
BASE_URL="${1:-http://localhost:8080/University}"
echo "[CHECK] $BASE_URL/api/ping"
curl -fsS --max-time 8 "$BASE_URL/api/ping" && echo
curl -fsS --max-time 8 "$BASE_URL/api/books?size=1" >/dev/null && echo "[OK] /api/books"
echo "HEALTHY"
