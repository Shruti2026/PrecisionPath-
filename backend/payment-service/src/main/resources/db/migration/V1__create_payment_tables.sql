CREATE TABLE payment_transactions (
                                      id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                      order_id BIGINT NOT NULL,
                                      user_id CHAR(36) NOT NULL,
                                      amount DECIMAL(12,2) NOT NULL,
                                      currency VARCHAR(3) NOT NULL DEFAULT 'INR',
                                      payment_mode VARCHAR(30) NOT NULL,
                                      provider VARCHAR(50),
                                      provider_reference VARCHAR(150),
                                      status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                                      paid_at TIMESTAMP NULL,
                                      created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                      updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                          ON UPDATE CURRENT_TIMESTAMP,
                                      CONSTRAINT chk_payment_amount CHECK (amount >= 0),
                                      INDEX idx_payment_order (order_id),
                                      INDEX idx_payment_user (user_id),
                                      INDEX idx_payment_status (status),
                                      INDEX idx_payment_provider_ref (provider_reference)
);

CREATE TABLE payment_attempts (
                                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  payment_transaction_id BIGINT NOT NULL,
                                  provider_order_id VARCHAR(150),
                                  provider_payment_id VARCHAR(150),
                                  attempt_number INT NOT NULL,
                                  status VARCHAR(30) NOT NULL DEFAULT 'INITIATED',
                                  failure_reason VARCHAR(500),
                                  attempted_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                  CONSTRAINT fk_attempt_transaction
                                      FOREIGN KEY (payment_transaction_id)
                                          REFERENCES payment_transactions(id),
                                  INDEX idx_attempt_transaction (payment_transaction_id)
);

CREATE TABLE refunds (
                         id BIGINT AUTO_INCREMENT PRIMARY KEY,
                         payment_transaction_id BIGINT NOT NULL,
                         provider_refund_id VARCHAR(150),
                         amount DECIMAL(12,2) NOT NULL,
                         reason VARCHAR(500),
                         status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                         refunded_at TIMESTAMP NULL,
                         created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         CONSTRAINT fk_refund_transaction
                             FOREIGN KEY (payment_transaction_id)
                                 REFERENCES payment_transactions(id),
                         CONSTRAINT chk_refund_amount CHECK (amount > 0),
                         INDEX idx_refund_transaction (payment_transaction_id)
);

CREATE TABLE invoices (
                          id BIGINT AUTO_INCREMENT PRIMARY KEY,
                          payment_transaction_id BIGINT NOT NULL,
                          invoice_number VARCHAR(100) NOT NULL,
                          file_key VARCHAR(500),
                          invoice_amount DECIMAL(12,2) NOT NULL,
                          issued_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          CONSTRAINT fk_invoice_transaction
                              FOREIGN KEY (payment_transaction_id)
                                  REFERENCES payment_transactions(id),
                          CONSTRAINT uk_invoice_number UNIQUE (invoice_number),
                          CONSTRAINT uk_invoice_transaction UNIQUE (payment_transaction_id)
);

CREATE TABLE payment_webhook_events (
                                        id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        provider VARCHAR(50) NOT NULL,
                                        provider_event_id VARCHAR(150) NOT NULL,
                                        event_type VARCHAR(100) NOT NULL,
                                        processing_status VARCHAR(30) NOT NULL DEFAULT 'RECEIVED',
                                        payload JSON,
                                        received_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                        processed_at TIMESTAMP NULL,
                                        CONSTRAINT uk_provider_event UNIQUE (
                                                                             provider, provider_event_id
                                            ),
                                        INDEX idx_webhook_status (processing_status)
);
