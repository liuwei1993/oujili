#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
JAR="${ROOT_DIR}/deploy/artifacts/msfast-nostalgia.jar"
CONFIG_DIR="${ROOT_DIR}/deploy/config"

if [[ ! -f "${JAR}" ]]; then
  echo "[error] 未找到 ${JAR}"
  echo "        请先执行：bash scripts/server-build.sh"
  exit 1
fi

if [[ ! -f "${CONFIG_DIR}/application.yml" ]]; then
  echo "[error] 未找到 ${CONFIG_DIR}/application.yml"
  echo "        请先执行：bash scripts/bootstrap.sh 并修改配置"
  exit 1
fi

echo "[info] 启动后端（加载外置配置：${CONFIG_DIR}/application.yml）"
exec java -Dfile.encoding=utf-8 -jar "${JAR}" --spring.config.additional-location="file:${CONFIG_DIR}/"

