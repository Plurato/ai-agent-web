#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$ROOT_DIR"

if ! command -v docker >/dev/null 2>&1; then
  echo "未检测到 docker，请先安装 Docker Desktop / Docker Engine。" >&2
  exit 1
fi

if ! docker compose version >/dev/null 2>&1; then
  echo "未检测到 docker compose，请升级 Docker（需支持 docker compose 子命令）。" >&2
  exit 1
fi

# 可选环境变量（与 docker-compose.yml 保持一致）
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-root123456}"
MYSQL_DATABASE="${MYSQL_DATABASE:-demo_db}"

# JWT_SECRET：若未设置则自动生成（至少 32 字符）
if [[ -z "${JWT_SECRET:-}" ]]; then
  if command -v openssl >/dev/null 2>&1; then
    JWT_SECRET="$(openssl rand -base64 48 | tr -d '\n')"
  else
    JWT_SECRET="$(LC_ALL=C tr -dc 'A-Za-z0-9' </dev/urandom | head -c 64)"
  fi
  export JWT_SECRET
fi

docker compose up -d --build

# 等待 MySQL 可用（最多 60 秒）
for i in $(seq 1 60); do
  if docker exec -i demo-mysql mysqladmin ping -h 127.0.0.1 -uroot -p"$MYSQL_ROOT_PASSWORD" --silent >/dev/null 2>&1; then
    break
  fi
  sleep 1
done

# 修复历史导入导致的中文乱码（只针对 t_app，且仅在检测到 mojibake 时更新）
tbl_exists="$(docker exec -i demo-mysql mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -Nse "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${MYSQL_DATABASE}' AND table_name='t_app';" 2>/dev/null | tr -d '\r')"
if [[ "$tbl_exists" == "1" ]]; then
  docker exec -i demo-mysql mysql -uroot -p"$MYSQL_ROOT_PASSWORD" -D "$MYSQL_DATABASE" <<'SQL' >/dev/null
SET NAMES utf8mb4;
UPDATE t_app
SET
  name = CONVERT(CAST(CONVERT(name USING latin1) AS BINARY) USING utf8mb4),
  description = CONVERT(CAST(CONVERT(description USING latin1) AS BINARY) USING utf8mb4),
  full_description = CONVERT(CAST(CONVERT(full_description USING latin1) AS BINARY) USING utf8mb4),
  author = CONVERT(CAST(CONVERT(author USING latin1) AS BINARY) USING utf8mb4),
  system_prompt = CONVERT(CAST(CONVERT(system_prompt USING latin1) AS BINARY) USING utf8mb4),
  tags = CONVERT(CAST(CONVERT(tags USING latin1) AS BINARY) USING utf8mb4)
WHERE name REGEXP '[Ãåä]';
SQL
fi

echo "部署完成：前端 http://localhost:8088  后端 http://localhost:8080"


