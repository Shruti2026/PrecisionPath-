package com.precisionpath.identity.repository;

import com.precisionpath.identity.entity.UserRole;
import com.precisionpath.identity.entity.UserRoleId;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface UserRoleRepository
        extends JpaRepository<UserRole, UserRoleId> {

    List<UserRole> findAllByIdUserId(String userId);

    boolean existsByIdUserIdAndIdRoleId(
            String userId, Long roleId
    );

    @Query(value = """
            SELECT r.role_name
            FROM roles r
            JOIN user_roles ur ON ur.role_id = r.id
            WHERE ur.user_id = :userId
            """, nativeQuery = true)
    List<String> findRoleNamesByUserId(
            @Param("userId") String userId
    );
}
