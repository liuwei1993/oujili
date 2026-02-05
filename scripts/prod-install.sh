#!/usr/bin/env bash
set -euo pipefail

# 生产/服务器安装脚本（需要 sudo）
# 功能：
# - 将 jar 与外置配置拷贝到 /opt/oujili
# - 安装 systemd 服务（msfast-nostalgia.service）
#
# 注意：
# - 本脚本不会帮你生成数据库表/静态资源 upload；请自行准备

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

APP_DIR="/opt/oujili"
CONFIG_DIR="${APP_DIR}/config"
JAR_SRC="${ROOT_DIR}/deploy/artifacts/msfast-nostalgia.jar"
JAR_DST="${APP_DIR}/msfast-nostalgia.jar"
CFG_SRC="${ROOT_DIR}/deploy/config/application.yml"
CFG_DST="${CONFIG_DIR}/application.yml"
SERVICE_SRC="${ROOT_DIR}/deploy/systemd/msfast-nostalgia.service"
SERVICE_DST="/etc/systemd/system/msfast-nostalgia.service"

if [[ $EUID -ne 0 ]]; then
  echo "[error] 需要 root 权限，请使用 sudo 执行：sudo bash scripts/prod-install.sh"
  exit 1
fi

if [[ ! -f "${JAR_SRC}" ]]; then
  echo "[error] 未找到 ${JAR_SRC}"
  echo "        请先执行：bash scripts/server-build.sh"
  exit 1
fi

if [[ ! -f "${CFG_SRC}" ]]; then
  echo "[error] 未找到 ${CFG_SRC}"
  echo "        请先执行：bash scripts/bootstrap.sh 并修改 deploy/config/application.yml"
  exit 1
fi

echo "[info] 创建目录：${APP_DIR}"
mkdir -p "${CONFIG_DIR}"

echo "[info] 拷贝 jar：${JAR_SRC} -> ${JAR_DST}"
cp "${JAR_SRC}" "${JAR_DST}"

echo "[info] 拷贝配置：${CFG_SRC} -> ${CFG_DST}"
cp "${CFG_SRC}" "${CFG_DST}"

echo "[info] 安装 systemd：${SERVICE_SRC} -> ${SERVICE_DST}"
cp "${SERVICE_SRC}" "${SERVICE_DST}"

echo "[info] 重新加载 systemd 并启用服务"
systemctl daemon-reload
systemctl enable msfast-nostalgia.service

echo
echo "[ok] 安装完成。下一步："
echo "  - 编辑 ${CFG_DST}，确认数据库/Redis/MinIO/密钥/静态资源路径"
echo "  - systemctl start msfast-nostalgia.service"
echo "  - systemctl status msfast-nostalgia.service --no-pager"

