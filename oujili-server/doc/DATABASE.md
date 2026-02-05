# 数据库设计文档

## 概述

欧几里（Oujili）项目数据库基于 MySQL 8.0+，采用 `utf8mb4` 字符集与 `utf8mb4_unicode_ci` 排序规则，以支持完整的 Unicode 字符（含 emoji）。

所有表均遵循 MyBatis Plus 约定：
- 每表包含 `id`（自增主键）、`create_time`、`update_time`、`delete_flag`（逻辑删除）
- 逻辑删除标记：`delete_flag = 0`（正常），`delete_flag = 1`（删除）

---

## 数据库初始化

### 方法 1：使用脚本（推荐）

```bash
bash scripts/db-init.sh [--host 127.0.0.1] [--user root] [--password 123456]
```

脚本会：
1. 验证 MySQL 连接
2. 导入 SQL 脚本（`oujili-server/doc/msfast_nostalgia.sql`）
3. 列出创建的所有表
4. 验证外键约束

### 方法 2：手动导入

```bash
mysql -h 127.0.0.1 -u root -p123456 < oujili-server/doc/msfast_nostalgia.sql
```

### 方法 3：Docker 环境

```bash
# 容器内执行
docker exec -it <mysql-container> mysql -u root -p123456 < msfast_nostalgia.sql

# 或进入容器后执行
docker exec -it <mysql-container> mysql -u root -p123456
source /tmp/msfast_nostalgia.sql;  # 若已拷贝到容器
```

---

## 表结构设计

### 1. `fr_user` —— 前台用户主表

**用途**：存储所有前台用户信息（注册用户）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `id` | INT | 自增主键 |
| `open_id` | VARCHAR(255) | 登陆账号（微信 openid 等），唯一索引 |
| `status` | VARCHAR(50) | 用户状态：`ENABLE`（启用）/ `DISABLE`（停用）/ `CANCEL`（注销） |
| `head_portrait` | VARCHAR(500) | 头像 URL |
| `nick_name` | VARCHAR(100) | 昵称 |
| `birthday` | DATETIME | 出生日期 |
| `height` | INT | 身高（单位：cm） |
| `profession` | VARCHAR(100) | 职业 |
| `gender` | VARCHAR(50) | 性别：`MALE`（男）/ `FEMALE`（女） |
| `school` | VARCHAR(255) | 毕业学校 |
| `education` | VARCHAR(50) | 最高学历：`JUNIOR`（初中）/ `HIGH`（高中）/ `ASSOCIATE`（大专）/ `BACHELOR`（本科）/ `MASTER`（硕士）/ `DOCTOR`（博士） |
| `about_me` | TEXT | 关于我（个人简介） |
| `interest` | VARCHAR(500) | 兴趣爱好 |
| `love_requirement` | TEXT | 择偶要求 |
| `lon` | VARCHAR(50) | 经度（高德地图） |
| `lat` | VARCHAR(50) | 纬度（高德地图） |
| `city` | VARCHAR(100) | 城市 |
| `marriage` | VARCHAR(50) | 婚姻状况：`SINGLE`（单身）/ `MARRIED`（已婚）/ `DIVORCED`（离异） |
| `annual_salary` | VARCHAR(50) | 年薪（枚举值） |
| `gold_balance` | INT | 金币余额（虚拟货币，用于充值购买功能） |
| `user_type` | VARCHAR(50) | 用户类型：`NORMAL`（真实用户）/ `DUMMY`（虚拟用户/机器人） |
| `img_list` | LONGTEXT | 相册（JSON 数组，存储图片 URL 列表） |
| `auth_status` | VARCHAR(50) | 资料认证状态：`NOT_SUBMITTED`/ `PENDING`/ `APPROVED`/ `REJECTED` |
| `wait_approved_img` | LONGTEXT | 待审核相册（JSON 数组） |
| `character_type` | LONGTEXT | 性格类型（JSON 对象，如 MBTI） |
| `lately_time` | DATETIME | 最近活动时间（用于展示"在线"状态） |
| `additional` | LONGTEXT | 附加字段（JSON 对象，扩展用） |

**索引**：
- `idx_open_id`：登陆查询
- `idx_status`：用户过滤
- `idx_city`：推荐地区过滤
- `idx_user_type`：虚拟用户识别

---

### 2. `fr_user_examine` —— 用户资料审核表

**用途**：记录用户资料、身份、学历等的审核历史与状态

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 关联 `fr_user.id`（外键） |
| `auth_type` | VARCHAR(50) | 审核类型：`PROFILE`（资料）/ `IDENTITY`（身份）/ `EDUCATION`（学历） |
| `auth_status` | VARCHAR(50) | 审核状态：`NOT_SUBMITTED`/ `PENDING`/ `APPROVED`/ `REJECTED` |
| `remarks` | TEXT | 审核备注（拒绝原因等） |

**用途场景**：
- 管理后台查询待审核用户列表（`auth_status = PENDING`）
- 审核通过/拒绝时更新状态
- 用户查看申请历史与拒绝原因

---

### 3. `fr_user_auth` —— 用户认证表

**用途**：存储用户认证材料（身份证、学位证等图片）与认证结果

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 关联用户（外键） |
| `auth_type` | VARCHAR(50) | 认证类型：`IDENTITY`（实名）/ `EDUCATION`（学历）/ `DOUBLE`（双重认证） |
| `auth_status` | VARCHAR(50) | 认证状态 |
| `img_list` | LONGTEXT | 认证材料图片（JSON 数组，上传到 MinIO） |

---

### 4. `user_matching` —— 用户匹配表（核心：双向喜欢解锁聊天）

**用途**：记录用户间的"喜欢"或"不喜欢"关系，实现双向喜欢后解锁聊天

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 操作者（喜欢的人） |
| `other_user` | INT | 被喜欢的用户 |
| `result` | BOOLEAN | `true`=喜欢，`false`=不喜欢（或不再喜欢） |
| `is_unlock` | BOOLEAN | 是否已解锁聊天（双向喜欢时 = true） |
| `desc_info` | VARCHAR(255) | 描述信息（如："一个北京的小姐姐"） |

**关键逻辑**：
- 用户 A 喜欢用户 B：插入 `(A, B, true)`
- 如果 B 也喜欢 A（存在 `(B, A, true)`），则两条记录的 `is_unlock` 置为 `true`，双方解锁聊天
- 用户可在"我喜欢"、"喜欢我"、"配对成功"三个列表中看到对方

**索引**：
- `idx_user_id` 和 `idx_other_user`：快速查询用户的喜欢列表与被喜欢列表

---

### 5. `user_to_like` —— 用户点赞关联表

**用途**：记录用户对动态、评论、回复的点赞关系

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 点赞用户 |
| `praise_type` | VARCHAR(50) | 点赞类型：`ARTICLE`（动态）/ `COMMENT`（评论）/ `REPLY`（回复） |
| `target_id` | INT | 目标 ID（动态 ID / 评论 ID / 回复 ID） |

**用途**：防重复点赞、快速查询点赞人列表

---

### 6. `article` —— 用户动态表

**用途**：存储用户发布的动态（类似朋友圈、微博）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 发布用户 |
| `content` | LONGTEXT | 动态文本内容 |
| `img` | LONGTEXT | 图片列表（JSON 数组，最多 9 张） |
| `comment_count` | INT | 评论总数（反范式化，用于排序） |
| `like_count` | INT | 点赞总数 |

---

### 7. `article_comment` —— 动态评论表

**用途**：存储对动态的评论

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `article_id` | INT | 所属动态（外键） |
| `user_id` | INT | 评论用户 |
| `content` | TEXT | 评论内容 |
| `like_count` | INT | 评论被点赞数 |
| `reply_count` | INT | 该评论下的回复数 |
| `last_comment_reply_id` | INT | 最近一条回复 ID（优化：快速展示最新回复预览） |

---

### 8. `comment_reply` —— 评论回复表

**用途**：记录对评论的回复（形成评论树/链）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `article_comment_id` | INT | 所属评论（外键） |
| `user_id` | INT | 回复用户 |
| `comment_reply_id` | INT | 回复的回复 ID（自引用，形成树） |
| `comment_reply_user_id` | INT | 被回复用户 ID（用于 @mention） |
| `content` | TEXT | 回复内容 |
| `like_count` | INT | 回复被点赞数 |

**回复链示例**：
```
评论 1
  ├─ 回复 1.1（回复用户 A）
  ├─ 回复 1.2（回复用户 B）
  └─ 回复 1.3（@mention 用户 C）
```

---

### 9. `message` —— 消息通知表

**用途**：存储点赞、评论、回复、系统消息等通知

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 收消息的用户 |
| `sender_id` | INT | 发送者用户 ID（如点赞者、评论者） |
| `category` | VARCHAR(50) | 消息类型：`LIKE`（点赞）/ `COMMENT`（评论）/ `REPLY`（回复）/ `SYSTEM`（系统） |
| `content` | LONGTEXT | 消息内容摘要 |
| `status` | VARCHAR(50) | 消息状态：`UNREAD`（未读）/ `READ`（已读） |
| `article_id` | INT | 关联动态 ID |
| `article_comment_id` | INT | 关联评论 ID |
| `comment_reply_id` | INT | 关联回复 ID |
| `article_content` | TEXT | 动态内容摘要（快速展示） |
| `article_img` | LONGTEXT | 动态图片（JSON 数组） |

**用途**：
- 未读消息通知（状态 = UNREAD）
- 消息列表展示（含动态/评论预览）
- 消息已读处理

---

### 10. `pay_order` —— 支付订单表

**用途**：记录用户充值、购买礼物等支付订单

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 用户 ID |
| `title` | VARCHAR(255) | 商品标题（如"充值 100 金币"） |
| `out_trade_no` | VARCHAR(255) | 商户订单号（第三方支付系统的订单 ID） |
| `total_fee` | INT | 订单金额（单位：元） |
| `status` | VARCHAR(50) | 订单状态：`PENDING`（待支付）/ `SUCCESS`（已支付）/ `FAILED`（失败）/ `REFUND`（已退款） |
| `product_no` | INT | 商品编号 |

**外部对接**：
- 支付成功时，订单状态变更为 `SUCCESS`
- 回调更新用户 `gold_balance`

---

### 11. `university` —— 大学/学校表

**用途**：维护学校列表（供用户选择毕业学校）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `name` | VARCHAR(255) | 学校名称 |

**使用场景**：
- 客户端展示学校下拉列表
- 用户搜索并选择毕业学校

---

### 12. `area` —— 地区/城市表

**用途**：维护省市县地区表（支持多级层级）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `region_code` | VARCHAR(50) | 地区代码（如 110000 表示北京） |
| `region_name` | VARCHAR(100) | 地区名称 |
| `parent_code` | VARCHAR(50) | 父级地区代码（实现省市县树形） |
| `sort` | INT | 排序权重 |

**层级示例**：
```
110000 北京（parent_code = NULL）
  ├─ 110100 北京市（parent_code = 110000）
  └─ 110200 县级市（parent_code = 110000）
```

**使用场景**：
- 用户注册时选择城市
- 推荐引擎基于城市过滤
- 地区榜单统计

---

### 13. `article_background` —— 用户个人中心背景图

**用途**：存储用户个人资料卡的背景图片

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 用户 ID（外键） |
| `background_url` | VARCHAR(500) | 背景图片 URL |

---

### 14. `recommend_config` —— 用户推荐配置表

**用途**：存储用户的推荐偏好（推荐时参照该配置过滤）

**字段说明**：

| 字段 | 类型 | 说明 |
|------|------|------|
| `user_id` | INT | 用户 ID（唯一约束） |
| `city` | LONGTEXT | 偏好城市列表（JSON 数组，如 ["北京", "上海"]） |
| `min_age` | INT | 最小年龄 |
| `max_age` | INT | 最大年龄 |

**使用场景**：
- 推荐算法：优先推荐符合用户偏好的对象
- 用户编辑偏好后实时更新

---

## 关键业务流程与数据关联

### 场景 1：用户注册与资料完善

```
1. 创建 fr_user 记录（status = ENABLE）
2. 用户上传头像、照片 → 存储到 MinIO，更新 fr_user.img_list
3. 用户完成学历认证 → 创建 fr_user_auth 记录
4. 管理后台审核 → 创建/更新 fr_user_examine 记录
5. 审核通过 → 更新 fr_user.auth_status = APPROVED
```

### 场景 2：用户配对与聊天解锁

```
1. 用户 A 向用户 B 发送"喜欢"信号 → 插入 user_matching(A, B, true)
2. 检查用户 B 是否也喜欢 A：
   - 若存在 user_matching(B, A, true)
   - 则更新两条记录 is_unlock = true
   - 为双方创建 message 通知（配对成功）
3. 双方解锁聊天，可通过 WebSocket IM 沟通
```

### 场景 3：动态发布与社区互动

```
1. 用户发布动态 → article 表
2. 用户 B 给动态点赞 → user_to_like(B, ARTICLE, article_id)，article.like_count++
3. 用户 C 评论 → article_comment，article.comment_count++
4. 用户 D 给评论回复 → comment_reply
5. 每个操作（点赞、评论、回复）都生成 message 通知动态作者
```

### 场景 4：支付与金币充值

```
1. 用户点击充值 → 创建 pay_order 记录（status = PENDING）
2. 调用第三方支付 API（微信支付）
3. 用户完成支付 → 微信回调，更新 pay_order.status = SUCCESS
4. 系统计算金币数量，增加 fr_user.gold_balance
5. 发送支付成功 message 通知
```

---

## 性能优化建议

### 索引优化

已建立的关键索引：
- `fr_user.idx_open_id`：快速登陆查询
- `user_matching.idx_user_id`、`idx_other_user`：快速查询喜欢关系
- `article.idx_user_id`、`idx_create_time`：按用户/时间查询动态
- `message.idx_user_id`、`idx_status`：查询用户消息与未读通知

建议补充的索引（根据实际查询频率）：
```sql
-- 推荐配置查询优化
CREATE INDEX idx_user_id ON recommend_config(user_id);

-- 消息按时间范围查询
CREATE INDEX idx_message_time ON message(user_id, create_time);

-- 学校名称搜索
CREATE INDEX idx_university_name ON university(name);
```

### 表分区（可选，大数据量时）

- `article`：按 `create_time` 月份分区
- `article_comment`：按关联动态分区
- `message`：按 `user_id` 哈希分区

### 缓存策略

- Redis 缓存用户信息（`fr_user:{user_id}`）
- 缓存用户的喜欢列表、消息未读数
- 缓存热点动态的点赞数、评论数

---

## 数据备份与恢复

### 定期备份

```bash
# 每日备份
mysqldump -h 127.0.0.1 -u root -p123456 msfast_nostalgia > backup_$(date +%Y%m%d).sql
```

### 恢复

```bash
mysql -h 127.0.0.1 -u root -p123456 msfast_nostalgia < backup_20250205.sql
```

---

## 常见问题

**Q1：为什么用逻辑删除而不是物理删除？**

A：保留用户数据便于：
- 数据恢复（用户误删）
- 数据分析与稽核（合规性）
- 统计历史用户数（DAU/MAU）

所有查询需在 WHERE 条件中加 `delete_flag = 0`（通常由 ORM/框架自动处理）。

**Q2：`img_list` 为什么用 JSON 而不是单独表？**

A：权衡考虑：
- **优点**：减少表数量，查询简单（一次 JSON 反序列化）
- **缺点**：不利于高频单张图搜索

现有设计适合相册图片数量有限（< 20 张）的场景。如需高并发图片搜索，可拆分成 `user_image` 表。

**Q3：双向喜欢的 `is_unlock` 字段会不会不一致？**

A：存在并发风险。建议：
- 在业务层加分布式锁（Redis）
- 数据库层面可用触发器或视图保证一致性
- 考虑使用 `is_unlock` 的反范式化（存在一条记录中表示"已解锁"）

**Q4：消息表会不会无限增长？**

A：是的，建议：
- 定期归档旧消息（> 90 天）到离线存储
- 定期清理已删除用户的消息
- 考虑消息分表或分区

---

## 参考资料

- [MySQL 8.0 官方文档](https://dev.mysql.com/doc/)
- [MyBatis Plus 官方文档](https://baomidou.com/)
- [高德地图 API](https://lbs.amap.com/)
