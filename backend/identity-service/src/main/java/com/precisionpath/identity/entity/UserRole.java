package com.precisionpath.identity.entity;

import jakarta.persistence.*;

@Entity
@Table(name = "user_roles")
public class UserRole {

    @EmbeddedId
    private UserRoleId id;

    public UserRole() {}

    public UserRole(String userId, Long roleId) {
        this.id = new UserRoleId(userId, roleId);
    }

    public UserRoleId getId() { return id; }
    public void setId(UserRoleId id) { this.id = id; }
}

