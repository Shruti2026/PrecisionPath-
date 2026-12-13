package com.precisionpath.identity.repository;

import com.precisionpath.identity.entity.UserRole;
import com.precisionpath.identity.entity.UserRoleId;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface UserRoleRepository
        extends JpaRepository<UserRole, UserRoleId> {

    List<UserRole> findAllByIdUserId(String userId);

    boolean existsByIdUserIdAndIdRoleId(
            String userId, Long roleId
    );
}

