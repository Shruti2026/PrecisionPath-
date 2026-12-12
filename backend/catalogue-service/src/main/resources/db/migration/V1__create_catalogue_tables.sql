
-- ============================================
-- CATALOGUE SERVICE - INITIAL SCHEMA
-- ============================================

CREATE TABLE test_categories (
                                 id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                 name VARCHAR(100) NOT NULL,
                                 description VARCHAR(500),
                                 active BOOLEAN NOT NULL DEFAULT TRUE,
                                 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                     ON UPDATE CURRENT_TIMESTAMP,
                                 CONSTRAINT uk_test_categories_name UNIQUE (name)
);

CREATE TABLE diagnostic_tests (
                                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  test_code VARCHAR(50) NOT NULL,
                                  name VARCHAR(150) NOT NULL,
                                  description TEXT,
                                  category_id BIGINT NOT NULL,
                                  price DECIMAL(10,2) NOT NULL,
                                  sample_type VARCHAR(100),
                                  preparation_instructions TEXT,
                                  estimated_turnaround_hours INT,
                                  active BOOLEAN NOT NULL DEFAULT TRUE,
                                  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                      ON UPDATE CURRENT_TIMESTAMP,

                                  CONSTRAINT uk_diagnostic_tests_code UNIQUE (test_code),
                                  CONSTRAINT fk_diagnostic_tests_category
                                      FOREIGN KEY (category_id)
                                          REFERENCES test_categories(id),
                                  CONSTRAINT chk_diagnostic_tests_price CHECK (price >= 0)
);

CREATE TABLE test_parameters (
                                 id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                 diagnostic_test_id BIGINT NOT NULL,
                                 parameter_name VARCHAR(150) NOT NULL,
                                 unit VARCHAR(50),
                                 reference_range VARCHAR(150),
                                 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                 CONSTRAINT fk_test_parameters_test
                                     FOREIGN KEY (diagnostic_test_id)
                                         REFERENCES diagnostic_tests(id)
);

CREATE INDEX idx_diagnostic_tests_category
    ON diagnostic_tests(category_id);

CREATE INDEX idx_diagnostic_tests_active
    ON diagnostic_tests(active);

CREATE INDEX idx_test_parameters_test
    ON test_parameters(diagnostic_test_id);
