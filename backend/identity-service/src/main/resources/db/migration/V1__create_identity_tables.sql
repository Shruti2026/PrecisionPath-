CREATE TABLE user_accounts (
                               id CHAR(36) PRIMARY KEY,
                               full_name VARCHAR(150) NOT NULL,
                               email VARCHAR(255) NOT NULL,
                               phone VARCHAR(20) NULL,
                               password_hash VARCHAR(255) NOT NULL,
                               status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
                               created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                   ON UPDATE CURRENT_TIMESTAMP,
                               CONSTRAINT uk_user_email UNIQUE (email),
                               CONSTRAINT uk_user_phone UNIQUE (phone),
                               INDEX idx_user_status (status)
);

CREATE TABLE patient_profiles (
                                  id CHAR(36) PRIMARY KEY,
                                  user_id CHAR(36) NOT NULL,
                                  full_name VARCHAR(150) NOT NULL,
                                  date_of_birth DATE,
                                  gender VARCHAR(30),
                                  relationship VARCHAR(50),
                                  blood_group VARCHAR(10),
                                  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                      ON UPDATE CURRENT_TIMESTAMP,
                                  CONSTRAINT fk_profile_user
                                      FOREIGN KEY (user_id) REFERENCES user_accounts(id),
                                  INDEX idx_profile_user (user_id)
);

CREATE TABLE roles (
                       id BIGINT PRIMARY KEY AUTO_INCREMENT,
                       role_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE user_roles (
                            user_id CHAR(36) NOT NULL,
                            role_id BIGINT NOT NULL,
                            PRIMARY KEY (user_id, role_id),
                            CONSTRAINT fk_user_roles_user
                                FOREIGN KEY (user_id) REFERENCES user_accounts(id),
                            CONSTRAINT fk_user_roles_role
                                FOREIGN KEY (role_id) REFERENCES roles(id)
);

CREATE TABLE refresh_tokens (
                                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                user_id CHAR(36) NOT NULL,
                                token_hash VARCHAR(255) NOT NULL UNIQUE,
                                expires_at TIMESTAMP NOT NULL,
                                revoked_at TIMESTAMP NULL,
                                created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                CONSTRAINT fk_refresh_user
                                    FOREIGN KEY (user_id) REFERENCES user_accounts(id),
                                INDEX idx_refresh_user (user_id),
                                INDEX idx_refresh_expiry (expires_at)
);

CREATE TABLE audit_logs (
                            id BIGINT PRIMARY KEY AUTO_INCREMENT,
                            actor_id CHAR(36) NULL,
                            action VARCHAR(100) NOT NULL,
                            resource_type VARCHAR(100),
                            resource_id VARCHAR(100),
                            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            INDEX idx_audit_actor (actor_id),
                            INDEX idx_audit_created (created_at)
);
