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
  exit 1
fi

docker compose --env-file "${ENV_FILE}" -f "${COMPOSE_FILE}" down
echo "[ok] 已停止中间件（保留数据卷：deploy/data/*）"

