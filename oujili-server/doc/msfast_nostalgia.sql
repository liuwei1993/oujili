/*
 * 欧几里项目 - 数据库初始化脚本
 * 项目：Social Dating App（类似青藤之恋）
 * 数据库：MySQL 8.0+
 * 字符集：utf8mb4
 * 排序规则：utf8mb4_unicode_ci
 */

/*============================================================
  前置配置：创建数据库
  ============================================================*/

DROP DATABASE IF EXISTS `msfast_nostalgia`;
CREATE DATABASE `msfast_nostalgia` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `msfast_nostalgia`;

/*============================================================
  表结构：前台用户主表
  ============================================================*/

CREATE TABLE `fr_user` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '用户ID',
  `open_id` VARCHAR(255) DEFAULT NULL COMMENT '登陆账号（微信openid等）',
  `status` VARCHAR(50) DEFAULT 'ENABLE' COMMENT '用户状态: ENABLE/DISABLE/CANCEL',
  `head_portrait` VARCHAR(500) DEFAULT NULL COMMENT '头像URL',
  `nick_name` VARCHAR(100) DEFAULT NULL COMMENT '昵称',
  `birthday` DATETIME DEFAULT NULL COMMENT '出生日期',
  `height` INT DEFAULT NULL COMMENT '身高(cm)',
  `profession` VARCHAR(100) DEFAULT NULL COMMENT '职业',
  `gender` VARCHAR(50) DEFAULT NULL COMMENT '性别: MALE/FEMALE',
  `school` VARCHAR(255) DEFAULT NULL COMMENT '毕业学校',
  `education` VARCHAR(50) DEFAULT NULL COMMENT '最高学历: JUNIOR/HIGH/ASSOCIATE/BACHELOR/MASTER/DOCTOR',
  `educational_type` VARCHAR(50) DEFAULT NULL COMMENT '学历类型',
  `about_me` TEXT DEFAULT NULL COMMENT '关于我',
  `interest` VARCHAR(500) DEFAULT NULL COMMENT '兴趣爱好',
  `love_requirement` TEXT DEFAULT NULL COMMENT '择偶要求',
  `lon` VARCHAR(50) DEFAULT NULL COMMENT '经度',
  `lat` VARCHAR(50) DEFAULT NULL COMMENT '纬度',
  `city` VARCHAR(100) DEFAULT NULL COMMENT '城市',
  `marriage` VARCHAR(50) DEFAULT NULL COMMENT '婚姻状况: SINGLE/MARRIED/DIVORCED',
  `love_goal` VARCHAR(50) DEFAULT NULL COMMENT '脱单目标',
  `emotional` VARCHAR(50) DEFAULT NULL COMMENT '感情状况',
  `annual_salary` VARCHAR(50) DEFAULT NULL COMMENT '年薪: UNDER_100K/100K_200K/200K_500K/500K_1M/OVER_1M',
  `we_chat_number` VARCHAR(100) DEFAULT NULL COMMENT '微信号',
  `img_list` LONGTEXT DEFAULT NULL COMMENT '相册（JSON列表）',
  `auth_status` VARCHAR(50) DEFAULT NULL COMMENT '资料认证状态: NOT_SUBMITTED/PENDING/APPROVED/REJECTED',
  `wait_approved_img` LONGTEXT DEFAULT NULL COMMENT '待审核相册（JSON列表）',
  `gold_balance` INT DEFAULT 0 COMMENT '金币余额',
  `user_type` VARCHAR(50) DEFAULT 'NORMAL' COMMENT '用户类型: NORMAL/DUMMY(虚拟用户)',
  `session_key` VARCHAR(255) DEFAULT NULL COMMENT '微信小程序sessionKey',
  `union_id` VARCHAR(255) DEFAULT NULL COMMENT '微信unionid',
  `character_type` LONGTEXT DEFAULT NULL COMMENT '性格类型（JSON）',
  `lately_time` DATETIME DEFAULT NULL COMMENT '最近活动时间',
  `additional` LONGTEXT DEFAULT NULL COMMENT '附加字段（JSON）',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记: 0=正常 1=删除',
  KEY `idx_open_id` (`open_id`),
  KEY `idx_user_type` (`user_type`),
  KEY `idx_status` (`status`),
  KEY `idx_city` (`city`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='前台用户主表';

/*============================================================
  表结构：用户资料审核
  ============================================================*/

CREATE TABLE `fr_user_examine` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '审核记录ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `auth_status` VARCHAR(50) DEFAULT NULL COMMENT '审核状态: NOT_SUBMITTED/PENDING/APPROVED/REJECTED',
  `remarks` TEXT DEFAULT NULL COMMENT '审核备注',
  `auth_type` VARCHAR(50) DEFAULT NULL COMMENT '审核类型: PROFILE(资料)/IDENTITY(身份)/EDUCATION(学历)',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_auth_status` (`auth_status`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户资料审核表';

/*============================================================
  表结构：用户认证（身份/学历等证明材料）
  ============================================================*/

CREATE TABLE `fr_user_auth` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '认证记录ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `auth_status` VARCHAR(50) DEFAULT NULL COMMENT '认证状态: NOT_SUBMITTED/PENDING/APPROVED/REJECTED',
  `auth_type` VARCHAR(50) DEFAULT NULL COMMENT '认证类型: IDENTITY(实名)/EDUCATION(学历)/DOUBLE(双重)',
  `img_list` LONGTEXT DEFAULT NULL COMMENT '认证材料（JSON列表：图片URL）',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_auth_type` (`auth_type`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户认证表';

/*============================================================
  表结构：用户匹配（双向喜欢）
  ============================================================*/

CREATE TABLE `user_matching` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '匹配记录ID',
  `user_id` INT NOT NULL COMMENT '用户ID（操作者）',
  `result` BOOLEAN DEFAULT FALSE COMMENT '结果: true=喜欢 false=不喜欢',
  `other_user` INT NOT NULL COMMENT '被喜欢的用户ID',
  `desc_info` VARCHAR(255) DEFAULT NULL COMMENT '描述信息（如：一个北京的小姐姐）',
  `is_unlock` BOOLEAN DEFAULT FALSE COMMENT '是否已解锁聊天: true=已解锁(双向喜欢) false=未解锁',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_other_user` (`other_user`),
  KEY `idx_result` (`result`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`),
  FOREIGN KEY (`other_user`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户匹配（喜欢）表';

/*============================================================
  表结构：用户点赞关联
  ============================================================*/

CREATE TABLE `user_to_like` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '点赞记录ID',
  `user_id` INT NOT NULL COMMENT '点赞用户ID',
  `praise_type` VARCHAR(50) DEFAULT NULL COMMENT '点赞类型: ARTICLE(动态)/COMMENT(评论)/REPLY(回复)',
  `target_id` INT NOT NULL COMMENT '目标ID（动态ID/评论ID/回复ID）',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_praise_type` (`praise_type`),
  KEY `idx_target_id` (`target_id`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户点赞关联表';

/*============================================================
  表结构：用户动态
  ============================================================*/

CREATE TABLE `article` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '动态ID',
  `user_id` INT NOT NULL COMMENT '发布用户ID',
  `content` LONGTEXT DEFAULT NULL COMMENT '动态内容',
  `img` LONGTEXT DEFAULT NULL COMMENT '图片列表（JSON数组，最多9张）',
  `comment_count` INT DEFAULT 0 COMMENT '评论数',
  `like_count` INT DEFAULT 0 COMMENT '点赞数',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_create_time` (`create_time`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户动态表（类似朋友圈）';

/*============================================================
  表结构：动态评论
  ============================================================*/

CREATE TABLE `article_comment` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '评论ID',
  `user_id` INT NOT NULL COMMENT '评论用户ID',
  `article_id` INT NOT NULL COMMENT '所属动态ID',
  `content` TEXT DEFAULT NULL COMMENT '评论内容',
  `like_count` INT DEFAULT 0 COMMENT '评论点赞数',
  `reply_count` INT DEFAULT 0 COMMENT '回复数',
  `last_comment_reply_id` INT DEFAULT NULL COMMENT '最近一条回复ID',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_article_id` (`article_id`),
  KEY `idx_create_time` (`create_time`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`),
  FOREIGN KEY (`article_id`) REFERENCES `article`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='动态评论表';

/*============================================================
  表结构：评论回复
  ============================================================*/

CREATE TABLE `comment_reply` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '回复ID',
  `user_id` INT NOT NULL COMMENT '回复用户ID',
  `article_comment_id` INT NOT NULL COMMENT '所属评论ID',
  `comment_reply_id` INT DEFAULT NULL COMMENT '回复的回复ID（形成回复链）',
  `comment_reply_user_id` INT DEFAULT NULL COMMENT '被回复用户ID',
  `content` TEXT DEFAULT NULL COMMENT '回复内容',
  `like_count` INT DEFAULT 0 COMMENT '回复点赞数',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_article_comment_id` (`article_comment_id`),
  KEY `idx_create_time` (`create_time`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`),
  FOREIGN KEY (`article_comment_id`) REFERENCES `article_comment`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='评论回复表';

/*============================================================
  表结构：消息通知
  ============================================================*/

CREATE TABLE `message` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '消息ID',
  `user_id` INT NOT NULL COMMENT '收消息的用户ID',
  `sender_id` INT DEFAULT NULL COMMENT '发送者用户ID',
  `content` LONGTEXT DEFAULT NULL COMMENT '消息内容',
  `category` VARCHAR(50) DEFAULT NULL COMMENT '消息类型: LIKE(喜欢)/COMMENT(评论)/REPLY(回复)/SYSTEM(系统)',
  `reply_id` INT DEFAULT NULL COMMENT '回复对象ID',
  `article_id` INT DEFAULT NULL COMMENT '相关动态ID',
  `article_comment_id` INT DEFAULT NULL COMMENT '相关评论ID',
  `comment_reply_id` INT DEFAULT NULL COMMENT '相关回复ID',
  `article_content` TEXT DEFAULT NULL COMMENT '动态内容摘要',
  `article_img` LONGTEXT DEFAULT NULL COMMENT '动态图片（JSON数组）',
  `status` VARCHAR(50) DEFAULT 'UNREAD' COMMENT '消息状态: UNREAD(未读)/READ(已读)',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_sender_id` (`sender_id`),
  KEY `idx_status` (`status`),
  KEY `idx_create_time` (`create_time`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`),
  FOREIGN KEY (`sender_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='消息通知表（点赞、评论等通知）';

/*============================================================
  表结构：支付订单
  ============================================================*/

CREATE TABLE `pay_order` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '订单ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `title` VARCHAR(255) DEFAULT NULL COMMENT '商品标题（如：充值100金币）',
  `out_trade_no` VARCHAR(255) UNIQUE DEFAULT NULL COMMENT '商户订单号（第三方支付系统的订单号）',
  `total_fee` INT DEFAULT NULL COMMENT '订单金额（单位：元）',
  `status` VARCHAR(50) DEFAULT 'PENDING' COMMENT '订单状态: PENDING(待支付)/SUCCESS(已支付)/FAILED(已失败)/REFUND(已退款)',
  `product_no` INT DEFAULT NULL COMMENT '商品编号',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  KEY `idx_out_trade_no` (`out_trade_no`),
  KEY `idx_status` (`status`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='支付订单表';

/*============================================================
  表结构：大学/学校
  ============================================================*/

CREATE TABLE `university` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '学校ID',
  `name` VARCHAR(255) NOT NULL COMMENT '学校名称',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_name` (`name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='大学/学校表';

/*============================================================
  表结构：地区/城市
  ============================================================*/

CREATE TABLE `area` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '地区ID',
  `region_code` VARCHAR(50) NOT NULL UNIQUE COMMENT '地区代码（如：110000 北京）',
  `region_name` VARCHAR(100) NOT NULL COMMENT '地区名称',
  `parent_code` VARCHAR(50) DEFAULT NULL COMMENT '父级地区代码（用于省->市->县的层级）',
  `sort` INT DEFAULT 0 COMMENT '排序权重',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_region_code` (`region_code`),
  KEY `idx_parent_code` (`parent_code`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='地区表（省市县）';

/*============================================================
  表结构：动态背景
  ============================================================*/

CREATE TABLE `article_background` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '背景ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `background_url` VARCHAR(500) DEFAULT NULL COMMENT '背景图片URL',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户个人中心背景图';

/*============================================================
  表结构：推荐配置（用户自定义的推荐偏好）
  ============================================================*/

CREATE TABLE `recommend_config` (
  `id` INT AUTO_INCREMENT PRIMARY KEY COMMENT '配置ID',
  `user_id` INT NOT NULL COMMENT '用户ID',
  `city` LONGTEXT DEFAULT NULL COMMENT '城市列表（JSON数组，如："北京","上海"）',
  `min_age` INT DEFAULT 18 COMMENT '最小年龄',
  `max_age` INT DEFAULT 50 COMMENT '最大年龄',
  `create_time` DATETIME DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  `update_time` DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  `delete_flag` TINYINT DEFAULT 0 COMMENT '删除标记',
  KEY `idx_user_id` (`user_id`),
  UNIQUE KEY `uniq_user_id` (`user_id`),
  FOREIGN KEY (`user_id`) REFERENCES `fr_user`(`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户推荐配置表';

/*============================================================
  初始化示例数据（可选）
  ============================================================*/

-- 插入示例大学
INSERT INTO `university` (`name`, `create_time`) VALUES
('清华大学', NOW()),
('北京大学', NOW()),
('复旦大学', NOW()),
('上海交通大学', NOW()),
('浙江大学', NOW());

-- 插入示例地区（省级）
INSERT INTO `area` (`region_code`, `region_name`, `parent_code`, `sort`, `create_time`) VALUES
('110000', '北京', NULL, 1, NOW()),
('120000', '天津', NULL, 2, NOW()),
('310000', '上海', NULL, 3, NOW()),
('440000', '广东', NULL, 4, NOW()),
('330000', '浙江', NULL, 5, NOW());

-- 插入示例市级地区（示例：北京的区）
INSERT INTO `area` (`region_code`, `region_name`, `parent_code`, `sort`, `create_time`) VALUES
('110100', '北京市', '110000', 1, NOW()),
('110200', '县级市', '110000', 2, NOW());

/*============================================================
  表结构校验完成
  ============================================================*/

COMMIT;
