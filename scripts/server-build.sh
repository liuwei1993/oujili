#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if ! command -v mvn >/dev/null 2>&1; then
  echo "[error] 未检测到 mvn（Maven），请先安装 Maven"
  exit 1
fi

echo "[info] 构建后端（msfast-nostalgia）..."
mvn -f "${ROOT_DIR}/oujili-server/pom.xml" -pl msfast-modules/msfast-nostalgia -am -DskipTests package

JAR_SRC="${ROOT_DIR}/oujili-server/msfast-modules/msfast-nostalgia/target/msfast-nostalgia.jar"
JAR_DST_DIR="${ROOT_DIR}/deploy/artifacts"
JAR_DST="${JAR_DST_DIR}/msfast-nostalgia.jar"

if [[ ! -f "${JAR_SRC}" ]]; then
  echo "[error] 未找到构建产物：${JAR_SRC}"
  exit 1
fi

mkdir -p "${JAR_DST_DIR}"
cp "${JAR_SRC}" "${JAR_DST}"
echo "[ok] 产物已拷贝：${JAR_DST}"

