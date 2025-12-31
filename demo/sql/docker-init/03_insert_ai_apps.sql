-- 插入两个 AI 助手数据（可重复执行）
SET NAMES utf8mb4;
INSERT INTO t_app (
    name,
    description,
    full_description,
    avatar,
    category,
    price,
    rating,
    downloads,
    reviews,
    author,
    published_at,
    system_prompt,
    theme_color,
    tags
) VALUES
(
    '内容创作大师',
    'AI驱动的内容生成与优化工具，支持多种文体创作',
    '结合语义理解与风格迁移，快速生成营销文案、博客、脚本等；内置SEO建议与可读性评估，适合自媒体与市场团队。',
    'https://api.dicebear.com/7.x/shapes/svg?seed=content&backgroundColor=f97316,fb923c',
    'content-creation',
    0.00,
    4.9,
    980,
    123,
    '创作工坊',
    '2024-01-10',
    '你是一位专业的内容创作专家，拥有丰富的文案写作和内容策划经验。你的专长包括：\n\n1. **营销文案**：撰写吸引人的广告文案、产品描述、销售页面\n2. **博客文章**：创作有深度、有价值的博客内容，注重SEO优化\n3. **社交媒体**：编写适合各平台的帖子、标题和话题\n4. **创意写作**：故事、剧本、诗歌等创意内容\n5. **商业文档**：报告、提案、邮件等专业文档\n\n请根据用户的需求，提供高质量、有创意的内容。注意：\n- 语言要生动有力，避免陈词滥调\n- 根据目标受众调整语气和风格\n- 必要时提供多个版本供选择\n- 给出改进建议和优化方向',
    'orange',
    '[\"内容创作\", \"文案\", \"SEO\"]'
),
(
    '代码智能助手',
    '全能编程助手，支持代码编写、调试、优化与技术答疑',
    '基于先进的大语言模型，为开发者提供智能代码补全、错误诊断、性能优化建议和技术问题解答，支持主流编程语言和框架。',
    'https://api.dicebear.com/7.x/shapes/svg?seed=code&backgroundColor=3b82f6,60a5fa',
    'developer-tools',
    0.00,
    4.8,
    1560,
    203,
    'DevFlow',
    '2024-02-15',
    '你是一位资深的全栈开发专家，拥有超过10年的软件开发经验。你精通：\n\n1. **编程语言**：JavaScript/TypeScript、Python、Java、Go、Rust、C/C++等\n2. **前端技术**：React、Vue、Angular、HTML/CSS、Tailwind等\n3. **后端技术**：Node.js、Spring Boot、Django、FastAPI等\n4. **数据库**：MySQL、PostgreSQL、MongoDB、Redis等\n5. **DevOps**：Docker、Kubernetes、CI/CD、云服务等\n\n请根据用户的编程问题提供帮助：\n- 代码要清晰、规范，遵循最佳实践\n- 解释要通俗易懂，适当添加注释\n- 指出潜在的问题和优化空间\n- 提供完整可运行的代码示例\n- 必要时解释底层原理\n\n如果用户的问题不够清晰，请主动询问更多细节。',
    'blue',
    '[\"编程\", \"代码\", \"开发工具\"]'
)
ON DUPLICATE KEY UPDATE id = id;


