-- 更新 t_app 表结构，添加 AI 助手所需的新字段
-- 执行此脚本前请确保已连接到 demo_db 数据库

-- 1. 先查看表结构
DESCRIBE t_app;

-- 2. 添加新字段（如果字段已存在会报错，可忽略）
-- 分开执行每个 ALTER TABLE 语句

-- 添加 system_prompt 字段
ALTER TABLE t_app ADD COLUMN system_prompt TEXT COMMENT 'AI系统提示词';

-- 添加 theme_color 字段
ALTER TABLE t_app ADD COLUMN theme_color VARCHAR(50) DEFAULT 'blue' COMMENT '主题颜色';

-- 添加 tags 字段
ALTER TABLE t_app ADD COLUMN tags VARCHAR(500) COMMENT '标签JSON数组';
