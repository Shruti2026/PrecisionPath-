package com.precisionpath.identity.entity;

import jakarta.persistence.*;
import java.io.Serializable;
import java.util.Objects;

@Embeddable
public class UserRoleId implements Serializable {

    @Column(name = "user_id", length = 36)
    private String userId;

    @Column(name = "role_id")
    private Long roleId;

    public UserRoleId() {}

    public UserRoleId(String userId, Long roleId) {
        this.userId = userId;
        this.roleId = roleId;
    }

    public String getUserId() { return userId; }
    public Long getRoleId() { return roleId; }

    @Override
    public boolean equals(Object obj) {
        if (this == obj) return true;
        if (!(obj instanceof UserRoleId other)) return false;
        return Objects.equals(userId, other.userId)
                && Objects.equals(roleId, other.roleId);
    }

    @Override
    public int hashCode() {
        return Objects.hash(userId, roleId);
    }
}

