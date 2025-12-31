-- 创建 t_app 表（AI 助手列表）
CREATE TABLE IF NOT EXISTS t_app (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500) DEFAULT NULL,
    full_description TEXT DEFAULT NULL,
    avatar VARCHAR(500) DEFAULT NULL,
    category VARCHAR(100) DEFAULT NULL,
    price DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    rating DECIMAL(3,1) NOT NULL DEFAULT 0.0,
    downloads INT NOT NULL DEFAULT 0,
    reviews INT NOT NULL DEFAULT 0,
    author VARCHAR(100) DEFAULT NULL,
    published_at DATE DEFAULT NULL,
    system_prompt TEXT DEFAULT NULL,
    theme_color VARCHAR(50) NOT NULL DEFAULT 'blue',
    tags VARCHAR(500) DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uk_app_name (name),
    INDEX idx_category (category),
    INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;


