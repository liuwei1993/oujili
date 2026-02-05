#!/bin/bash

################################################################################
# 数据库初始化脚本
# 功能：
#   1. 检查 MySQL 连接
#   2. 导入数据库初始化 SQL
#   3. 验证表结构
# 
# 使用方法：
#   ./scripts/db-init.sh                           # 使用默认配置
#   ./scripts/db-init.sh --host 127.0.0.1 --user root --password 123456
#
################################################################################

set -e

# 默认配置（可通过参数覆盖）
DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_USER="${DB_USER:-root}"
DB_PASSWORD="${DB_PASSWORD:-123456}"
DB_NAME="msfast_nostalgia"
SQL_FILE="oujili-server/doc/msfast_nostalgia.sql"

# 日志颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 打印使用说明
print_usage() {
    echo "使用方法："
    echo "  $0 [options]"
    echo ""
    echo "可选参数："
    echo "  --host HOST          MySQL 主机（默认: 127.0.0.1）"
    echo "  --port PORT          MySQL 端口（默认: 3306）"
    echo "  --user USER          MySQL 用户（默认: root）"
    echo "  --password PASSWORD  MySQL 密码（默认: 123456）"
    echo "  --help               显示帮助信息"
}

# 解析命令行参数
while [[ $# -gt 0 ]]; do
    case $1 in
        --host)
            DB_HOST="$2"
            shift 2
            ;;
        --port)
            DB_PORT="$2"
            shift 2
            ;;
        --user)
            DB_USER="$2"
            shift 2
            ;;
        --password)
            DB_PASSWORD="$2"
            shift 2
            ;;
        --help)
            print_usage
            exit 0
            ;;
        *)
            log_error "未知参数: $1"
            print_usage
            exit 1
            ;;
    esac
done

# 进入脚本所在目录
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
cd "$SCRIPT_DIR/.."

log_info "=========================================="
log_info "开始初始化数据库"
log_info "=========================================="
log_info "MySQL 服务器: $DB_HOST:$DB_PORT"
log_info "数据库名: $DB_NAME"
log_info "SQL 脚本: $SQL_FILE"

# 检查 SQL 文件是否存在
if [ ! -f "$SQL_FILE" ]; then
    log_error "SQL 文件不存在: $SQL_FILE"
    exit 1
fi

log_info ""
log_info "1. 测试 MySQL 连接..."

# 测试连接
if ! mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" -e "SELECT 1" > /dev/null 2>&1; then
    log_error "无法连接到 MySQL，请检查:"
    echo "  - MySQL 服务是否运行"
    echo "  - 主机、端口、用户名、密码是否正确"
    exit 1
fi
log_info "✓ MySQL 连接成功"

log_info ""
log_info "2. 导入 SQL 脚本..."

# 导入 SQL
if mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" < "$SQL_FILE"; then
    log_info "✓ SQL 导入成功"
else
    log_error "SQL 导入失败"
    exit 1
fi

log_info ""
log_info "3. 验证表结构..."

# 验证表个数
TABLE_COUNT=$(mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "SHOW TABLES;" | wc -l)
EXPECTED_TABLES=11  # 11 个表（fr_user, fr_user_examine, 等）
ACTUAL_TABLES=$((TABLE_COUNT - 1))  # 减去 "Tables_in_msfast_nostalgia" 这一行

log_info "数据库中的表数: $ACTUAL_TABLES"

# 列出所有表
log_info ""
log_info "创建的表列表："
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "
    SELECT 
        TABLE_NAME,
        TABLE_ROWS,
        DATA_LENGTH,
        INDEX_LENGTH
    FROM information_schema.TABLES
    WHERE TABLE_SCHEMA = '$DB_NAME'
    ORDER BY TABLE_NAME;
"

log_info ""
log_info "4. 检查关键表结构..."

# 检查 fr_user 表的关键字段
log_info ""
log_info "fr_user 表结构（部分）:"
mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "DESCRIBE fr_user;" | head -10

log_info ""
log_info "5. 验证外键约束..."

mysql -h "$DB_HOST" -P "$DB_PORT" -u "$DB_USER" -p"$DB_PASSWORD" "$DB_NAME" -e "
    SELECT 
        TABLE_NAME,
        COLUMN_NAME,
        CONSTRAINT_NAME,
        REFERENCED_TABLE_NAME
    FROM information_schema.KEY_COLUMN_USAGE
    WHERE TABLE_SCHEMA = '$DB_NAME'
        AND REFERENCED_TABLE_NAME IS NOT NULL
    ORDER BY TABLE_NAME;
"

log_info ""
log_info "=========================================="
log_info "✓ 数据库初始化完成！"
log_info "=========================================="
log_info ""
log_info "后续步骤:"
log_info "1. 修改 deploy/config/application.yml 中的数据库配置"
log_info "2. 启动后端服务"
log_info "3. 通过 Swagger 测试 API"
log_info ""
