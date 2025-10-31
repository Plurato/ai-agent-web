package Maven.Project.auth.mapper;

import Maven.Project.auth.entity.UserEntity;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;

@Mapper
public interface UserMapper {
    UserEntity findByUsername(@Param("username") String username);
    
    void insert(UserEntity user);
    
    UserEntity findById(@Param("id") Long id);
}

