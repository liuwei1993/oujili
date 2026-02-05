#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENV_FILE="${ROOT_DIR}/deploy/env/compose.env"
COMPOSE_FILE="${ROOT_DIR}/deploy/docker-compose.middleware.yml"

if ! command -v docker >/dev/null 2>&1; then
  echo "[error] 未检测到 docker，请先安装 Docker"
  exit 1
fi

if [[ ! -f "${ENV_FILE}" ]]; then
  echo "[error] 未找到 ${ENV_FILE}"
  echo "        请先执行：bash scripts/bootstrap.sh"
  exit 1
fi

docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" up -d

echo
echo "[ok] 中间件已启动："
echo "  - MySQL  : 127.0.0.1:3306"
echo "  - Redis  : 127.0.0.1:6379（requirepass）"
echo "  - MinIO  : 127.0.0.1:9000（Console: :9001）"

