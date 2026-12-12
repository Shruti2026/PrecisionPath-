CREATE TABLE notifications (
                               id BIGINT PRIMARY KEY AUTO_INCREMENT,
                               user_id BIGINT NOT NULL,
                               recipient VARCHAR(255) NOT NULL,
                               channel VARCHAR(30) NOT NULL,
                               template_code VARCHAR(100),
                               subject VARCHAR(255),
                               message_body TEXT NOT NULL,
                               notification_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                               related_entity_type VARCHAR(50),
                               related_entity_id BIGINT,
                               created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               sent_at TIMESTAMP NULL,
                               read_at TIMESTAMP NULL,
                               updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                   ON UPDATE CURRENT_TIMESTAMP,
                               INDEX idx_notifications_user (user_id),
                               INDEX idx_notifications_status (notification_status),
                               INDEX idx_notifications_created (created_at)
);

CREATE TABLE notification_preferences (
                                          id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                          user_id BIGINT NOT NULL,
                                          channel VARCHAR(30) NOT NULL,
                                          enabled BOOLEAN NOT NULL DEFAULT TRUE,
                                          created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                          updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                              ON UPDATE CURRENT_TIMESTAMP,
                                          CONSTRAINT uk_notification_user_channel UNIQUE (user_id, channel)
);

CREATE TABLE notification_templates (
                                        id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                        template_code VARCHAR(100) NOT NULL,
                                        channel VARCHAR(30) NOT NULL,
                                        subject_template VARCHAR(255),
                                        body_template TEXT NOT NULL,
                                        active BOOLEAN NOT NULL DEFAULT TRUE,
                                        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                            ON UPDATE CURRENT_TIMESTAMP,
                                        CONSTRAINT uk_template_code_channel UNIQUE (template_code, channel)
);

CREATE TABLE scheduled_reminders (
                                     id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                     user_id BIGINT NOT NULL,
                                     notification_id BIGINT NULL,
                                     related_entity_type VARCHAR(50),
                                     related_entity_id BIGINT,
                                     scheduled_at TIMESTAMP NOT NULL,
                                     reminder_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                                     attempts INT NOT NULL DEFAULT 0,
                                     processed_at TIMESTAMP NULL,
                                     created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                     CONSTRAINT fk_reminder_notification
                                         FOREIGN KEY (notification_id) REFERENCES notifications(id),
                                     INDEX idx_reminders_due (reminder_status, scheduled_at)
);

CREATE TABLE notification_delivery_attempts (
                                                id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                                notification_id BIGINT NOT NULL,
                                                attempt_number INT NOT NULL,
                                                provider VARCHAR(100),
                                                provider_message_id VARCHAR(255),
                                                delivery_status VARCHAR(30) NOT NULL,
                                                failure_reason TEXT,
                                                attempted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                                CONSTRAINT fk_delivery_notification
                                                    FOREIGN KEY (notification_id) REFERENCES notifications(id),
                                                CONSTRAINT uk_notification_attempt UNIQUE (notification_id, attempt_number),
                                                INDEX idx_delivery_status (delivery_status)
);
