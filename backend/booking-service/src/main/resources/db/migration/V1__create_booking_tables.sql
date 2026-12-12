CREATE TABLE carts (
                       id BIGINT AUTO_INCREMENT PRIMARY KEY,
                       user_id CHAR(36) NOT NULL,
                       patient_profile_id CHAR(36) NOT NULL,
                       status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                       updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                           ON UPDATE CURRENT_TIMESTAMP,
                       INDEX idx_carts_user (user_id),
                       INDEX idx_carts_patient (patient_profile_id)
);

CREATE TABLE cart_items (
                            id BIGINT AUTO_INCREMENT PRIMARY KEY,
                            cart_id BIGINT NOT NULL,
                            test_id BIGINT NOT NULL,
                            quantity INT NOT NULL DEFAULT 1,
                            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                            CONSTRAINT fk_cart_items_cart
                                FOREIGN KEY (cart_id) REFERENCES carts(id),
                            CONSTRAINT chk_cart_item_quantity CHECK (quantity > 0),
                            INDEX idx_cart_items_test (test_id)
);

CREATE TABLE orders (
                        id BIGINT AUTO_INCREMENT PRIMARY KEY,
                        user_id CHAR(36) NOT NULL,
                        patient_profile_id CHAR(36) NOT NULL,
                        total_amount DECIMAL(12,2) NOT NULL,
                        currency VARCHAR(3) NOT NULL DEFAULT 'INR',
                        status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                        idempotency_key VARCHAR(100) NOT NULL,
                        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                        updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                            ON UPDATE CURRENT_TIMESTAMP,
                        CONSTRAINT uk_orders_idempotency UNIQUE (idempotency_key),
                        CONSTRAINT chk_orders_amount CHECK (total_amount >= 0),
                        INDEX idx_orders_user (user_id),
                        INDEX idx_orders_patient (patient_profile_id),
                        INDEX idx_orders_status (status)
);

CREATE TABLE order_items (
                             id BIGINT AUTO_INCREMENT PRIMARY KEY,
                             order_id BIGINT NOT NULL,
                             test_id BIGINT NOT NULL,
                             test_name_snapshot VARCHAR(150) NOT NULL,
                             price_snapshot DECIMAL(12,2) NOT NULL,
                             preparation_snapshot TEXT,
                             quantity INT NOT NULL DEFAULT 1,
                             CONSTRAINT fk_order_items_order
                                 FOREIGN KEY (order_id) REFERENCES orders(id),
                             CONSTRAINT chk_order_item_price CHECK (price_snapshot >= 0),
                             CONSTRAINT chk_order_item_quantity CHECK (quantity > 0)
);

CREATE TABLE prescriptions (
                               id BIGINT AUTO_INCREMENT PRIMARY KEY,
                               order_id BIGINT NOT NULL,
                               file_key VARCHAR(500) NOT NULL,
                               validation_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                               uploaded_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               CONSTRAINT fk_prescriptions_order
                                   FOREIGN KEY (order_id) REFERENCES orders(id)
);

CREATE TABLE booking_status_history (
                                        id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        order_id BIGINT NOT NULL,
                                        old_status VARCHAR(30),
                                        new_status VARCHAR(30) NOT NULL,
                                        changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                        CONSTRAINT fk_booking_history_order
                                            FOREIGN KEY (order_id) REFERENCES orders(id),
                                        INDEX idx_booking_history_order (order_id)
);
