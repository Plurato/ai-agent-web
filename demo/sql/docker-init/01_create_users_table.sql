-- 创建 users 表（用于登录/个人信息）
SET NAMES utf8mb4;
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) DEFAULT NULL,
    organization VARCHAR(100) DEFAULT NULL,
    phone VARCHAR(30) DEFAULT NULL,
    bio TEXT DEFAULT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'user',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 插入管理员初始账号（admin / 123456）
-- 管理员账号由后端启动时自动创建/修复（避免在 SQL 中硬编码 BCrypt hash）


