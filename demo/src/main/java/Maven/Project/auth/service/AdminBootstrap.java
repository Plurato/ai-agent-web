package Maven.Project.auth.service;

import Maven.Project.auth.entity.UserEntity;
import Maven.Project.auth.mapper.UserMapper;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;

/**
 * 启动时确保存在 admin 账号，并保证其密码与角色正确。
 * 这样避免在 SQL 初始化脚本中硬编码 BCrypt hash（容易写错且不可读）。
 */
@Component
public class AdminBootstrap implements ApplicationRunner {

    private static final Logger log = LoggerFactory.getLogger(AdminBootstrap.class);

    private final UserMapper userMapper;
    private final BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

    @Value("${admin.init.username:admin}")
    private String adminUsername;

    @Value("${admin.init.password:123456}")
    private String adminPassword;

    @Value("${admin.init.enabled:true}")
    private boolean enabled;

    public AdminBootstrap(UserMapper userMapper) {
        this.userMapper = userMapper;
    }

    @Override
    public void run(ApplicationArguments args) {
        if (!enabled) {
            return;
        }

        if (adminUsername == null || adminUsername.isBlank()) {
            adminUsername = "admin";
        }
        if (adminPassword == null || adminPassword.length() < 6) {
            log.warn("admin.init.password 未设置或长度不足，跳过管理员初始化");
            return;
        }

        UserEntity existing = userMapper.findByUsername(adminUsername);
        if (existing == null) {
            UserEntity user = new UserEntity();
            user.setUsername(adminUsername);
            user.setPassword(passwordEncoder.encode(adminPassword));
            user.setRole("admin");
            user.setCreatedAt(LocalDateTime.now());
            userMapper.insert(user);
            log.warn("已创建初始管理员账号：{}（默认密码来自 admin.init.password）", adminUsername);
            return;
        }

        boolean needFixPassword = existing.getPassword() == null || !passwordEncoder.matches(adminPassword, existing.getPassword());
        boolean needFixRole = existing.getRole() == null || !"admin".equals(existing.getRole());

        if (needFixPassword || needFixRole) {
            String newHash = needFixPassword ? passwordEncoder.encode(adminPassword) : existing.getPassword();
            String newRole = needFixRole ? "admin" : existing.getRole();
            userMapper.updatePasswordAndRoleByUsername(adminUsername, newHash, newRole);
            log.warn("已修复管理员账号 {} 的{}{}", adminUsername,
                    needFixPassword ? "密码" : "",
                    (needFixPassword && needFixRole) ? "与角色" : (needFixRole ? "角色" : ""));
        }
    }
}


