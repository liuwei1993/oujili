#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

mkdir -p "${ROOT_DIR}/deploy/env" "${ROOT_DIR}/deploy/config" "${ROOT_DIR}/deploy/data" "${ROOT_DIR}/deploy/artifacts"

if [[ ! -f "${ROOT_DIR}/deploy/env/compose.env" ]]; then
  if [[ -f "${ROOT_DIR}/deploy/env/compose.env.example" ]]; then
    cp "${ROOT_DIR}/deploy/env/compose.env.example" "${ROOT_DIR}/deploy/env/compose.env"
    echo "[ok] 已生成 deploy/env/compose.env（请按需修改）"
  fi
fi

if [[ ! -f "${ROOT_DIR}/deploy/config/application.yml" ]]; then
  if [[ -f "${ROOT_DIR}/deploy/config/application.yml.example" ]]; then
    cp "${ROOT_DIR}/deploy/config/application.yml.example" "${ROOT_DIR}/deploy/config/application.yml"
    echo "[ok] 已生成 deploy/config/application.yml（请按需修改）"
  fi
fi

if [[ ! -f "${ROOT_DIR}/manage/.env.development" ]]; then
  if [[ -f "${ROOT_DIR}/manage/env.development.example" ]]; then
    cp "${ROOT_DIR}/manage/env.development.example" "${ROOT_DIR}/manage/.env.development"
    echo "[ok] 已生成 manage/.env.development（本地开发用）"
  else
    echo "[warn] 未找到 manage/env.development.example，跳过管理端 env 生成"
  fi
fi

echo
echo "下一步建议："
echo "  1) 修改 deploy/env/compose.env（MySQL/Redis/MinIO 密码等）"
echo "  2) bash scripts/dev-middleware-up.sh"
echo "  3) 修改 deploy/config/application.yml（数据库/Redis/MinIO/密钥/静态资源路径）"
echo "  4) bash scripts/server-build.sh && bash scripts/server-run-local.sh"

