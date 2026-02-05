## 部署与环境脚本（仓库内置）

### 你需要提前准备的东西

- **JDK 8**、**Maven**（构建后端 jar）
- **Docker + docker compose**（一键启动 MySQL/Redis/MinIO；可选 Nginx）
- **MySQL client**（导入 SQL；可选，或在容器中执行）
- 本项目运行需要的 **upload 静态资源目录**
  - SQL 初始化脚本已包含在 `oujili-server/doc/msfast_nostalgia.sql`
  - `upload/` 静态资源目录需要你自行准备/获取

---

### 0) 初始化数据库（第一次必须）

1. 启动 MySQL 容器（如果还没启动）：

```bash
cd deploy
docker-compose -f docker-compose.middleware.yml up -d mysql
```

2. 等待 MySQL 就绪（约 10-20 秒），然后初始化数据库：

```bash
bash scripts/db-init.sh [--host 127.0.0.1] [--user root] [--password 123456]
```

- 会自动创建 `msfast_nostalgia` 数据库与所有表
- 可通过参数指定不同的 MySQL 连接信息
- 脚本会列出创建的表与验证外键约束

3. 验证导入成功后，继续后续步骤

---

### 1) 一键启动中间件（本地开发/服务器都可用）

1. 复制环境变量模板并按需修改：

```bash
cp deploy/env/compose.env.example deploy/env/compose.env
```

2. 启动中间件（MySQL、Redis、MinIO）：

```bash
bash scripts/dev-middleware-up.sh
```

3. 停止并清理：

```bash
bash scripts/dev-middleware-down.sh
```

---

### 2) 构建并运行后端（jar）

1. 生成后端配置（首次会从模板拷贝）：

```bash
bash scripts/bootstrap.sh
```

2. 构建 jar：

```bash
bash scripts/server-build.sh
```

3. 本地运行（读取 `deploy/config/application.yml`）：

```bash
bash scripts/server-run-local.sh
```

---

### 3) Nginx 与 systemd（生产可选）

- Nginx 模板：`deploy/nginx/oujili.conf.example`
  - 复制并编辑：`sudo cp deploy/nginx/oujili.conf.example /etc/nginx/conf.d/oujili.conf`
  - 使用脚本安装（可选）：`bash scripts/nginx-install.sh`
- systemd 服务模板：`deploy/systemd/msfast-nostalgia.service`
  - 复制并编辑：`sudo cp deploy/systemd/msfast-nostalgia.service /etc/systemd/system/`
  - 使用脚本安装（可选）：`bash scripts/prod-install.sh`

> 生产环境建议把敏感信息（小程序 secret、支付 key、JWT secret 等）从 `application.yml` 剥离到外部配置，并做好权限控制与轮换。

---

### 完整快速启动流程（本地开发）

```bash
# 1. 生成所有配置文件
bash scripts/bootstrap.sh

# 2. 启动中间件
bash scripts/dev-middleware-up.sh

# 3. 初始化数据库（首次）
bash scripts/db-init.sh

# 4. 构建后端 jar
bash scripts/server-build.sh

# 5. 运行后端
bash scripts/server-run-local.sh

# 6. 启动管理后台（新终端）
cd manage
npm install
npm run dev
# 修改 src/utils/request.js 中的 baseURL 或使用 .env.development

# 7. 启动客户端（HBuilderX 或 vue-cli）
cd uni-client
# HBuilderX 打开，或在浏览器测试 H5

# 8. 通过 Nginx 本地代理（可选）
# 见 deploy/nginx/oujili.conf.example
```

### 常见问题排查

**MySQL 导入失败？**
- 检查 MySQL 是否运行：`docker ps | grep mysql`
- 查看 MySQL 日志：`docker logs <container-id>`
- 手动进入 MySQL 执行 SQL：
  ```bash
  docker exec -it <mysql-container> mysql -u root -p123456
  source /tmp/msfast_nostalgia.sql;  # 若已拷贝到容器
  ```

**后端启动失败？**
- 检查 `deploy/config/application.yml` 中的数据库/Redis/MinIO 地址
- 确保中间件容器已启动：`docker-compose -f deploy/docker-compose.middleware.yml ps`
- 查看后端日志找出具体错误

**客户端无法连接后端？**
- 管理后台：检查 `.env.development` 中的 `BACKGROUND_APPLICATION_URL`
- uni-client：修改 `util/api.js` 中的 `BASE_URL`
- 确保 Nginx 反代配置正确（如使用 Nginx）
