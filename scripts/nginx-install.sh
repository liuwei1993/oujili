#!/usr/bin/env bash
set -euo pipefail

# Nginx 配置安装脚本（需要 sudo）
# - 将 deploy/nginx/oujili.conf.example 复制到 sites-enabled（路径按你的发行版可能不同）
#
# 说明：
# - Ubuntu/Debian 常用：/etc/nginx/sites-available + sites-enabled
# - CentOS/RHEL 常用：/etc/nginx/conf.d

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC="${ROOT_DIR}/deploy/nginx/oujili.conf.example"

if [[ $EUID -ne 0 ]]; then
  echo "[error] 需要 root 权限，请用 sudo 执行：sudo bash scripts/nginx-install.sh"
  exit 1
fi

if [[ ! -f "${SRC}" ]]; then
  echo "[error] 未找到 ${SRC}"
  exit 1
fi

if [[ -d "/etc/nginx/conf.d" ]]; then
  DST="/etc/nginx/conf.d/oujili.conf"
  echo "[info] 安装到 ${DST}"
  cp "${SRC}" "${DST}"
elif [[ -d "/etc/nginx/sites-available" ]]; then
  AVAIL="/etc/nginx/sites-available/oujili.conf"
  ENABLED="/etc/nginx/sites-enabled/oujili.conf"
  echo "[info] 安装到 ${AVAIL}"
  cp "${SRC}" "${AVAIL}"
  ln -sf "${AVAIL}" "${ENABLED}"
else
  echo "[error] 未识别 Nginx 配置目录（/etc/nginx/conf.d 或 /etc/nginx/sites-available 不存在）"
  exit 1
fi

echo "[info] 语法检查：nginx -t"
nginx -t

echo "[info] 重载 Nginx：systemctl reload nginx"
systemctl reload nginx

echo "[ok] Nginx 配置已安装并重载（请记得把 server_name / 证书 / 路径按实际修改）"

