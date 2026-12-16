
-- ============================================
-- CATALOGUE SERVICE - V2 SCHEMA EXTENSION
-- ============================================

-- 1. Extend diagnostic test information
ALTER TABLE diagnostic_tests
    ADD COLUMN duration_minutes INT NULL,
    ADD COLUMN fasting_required BOOLEAN NOT NULL DEFAULT FALSE,
    ADD COLUMN prescription_required BOOLEAN NOT NULL DEFAULT FALSE;

-- 2. Preparation instructions
CREATE TABLE test_preparations (
                                   id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   diagnostic_test_id BIGINT NOT NULL,
                                   instructions TEXT,
                                   additional_notes TEXT,
                                   created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                       ON UPDATE CURRENT_TIMESTAMP,

                                   CONSTRAINT uk_test_preparations_test
                                       UNIQUE (diagnostic_test_id),

                                   CONSTRAINT fk_test_preparations_test
                                       FOREIGN KEY (diagnostic_test_id)
                                           REFERENCES diagnostic_tests(id)
);

-- Preserve existing preparation instructions
INSERT INTO test_preparations (diagnostic_test_id, instructions)
SELECT id, preparation_instructions
FROM diagnostic_tests
WHERE preparation_instructions IS NOT NULL;

-- 3. Price history
CREATE TABLE test_price_history (
                                    id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                    diagnostic_test_id BIGINT NOT NULL,
                                    price DECIMAL(10,2) NOT NULL,
                                    currency CHAR(3) NOT NULL DEFAULT 'INR',
                                    effective_from TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                    effective_to TIMESTAMP NULL,
                                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                    CONSTRAINT fk_test_price_history_test
                                        FOREIGN KEY (diagnostic_test_id)
                                            REFERENCES diagnostic_tests(id),

                                    CONSTRAINT chk_test_price_history_price
                                        CHECK (price >= 0),

                                    CONSTRAINT chk_test_price_history_dates
                                        CHECK (effective_to IS NULL OR effective_to > effective_from)
);

CREATE INDEX idx_test_price_history_test
    ON test_price_history(diagnostic_test_id);

CREATE INDEX idx_test_price_history_effective_dates
    ON test_price_history(effective_from, effective_to);

-- Preserve existing prices as the initial price history
INSERT INTO test_price_history (
    diagnostic_test_id,
    price,
    currency,
    effective_from
)
SELECT
    id,
    price,
    'INR',
    created_at
FROM diagnostic_tests;

-- 4. Resource requirements
CREATE TABLE test_resource_requirements (
                                            id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                            diagnostic_test_id BIGINT NOT NULL,
                                            resource_type VARCHAR(50) NOT NULL,
                                            resource_name VARCHAR(150) NOT NULL,
                                            quantity_required INT NOT NULL DEFAULT 1,
                                            notes VARCHAR(500),
                                            active BOOLEAN NOT NULL DEFAULT TRUE,
                                            created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                            CONSTRAINT fk_test_resource_requirements_test
                                                FOREIGN KEY (diagnostic_test_id)
                                                    REFERENCES diagnostic_tests(id),

                                            CONSTRAINT chk_resource_quantity
                                                CHECK (quantity_required > 0)
);

CREATE INDEX idx_test_resource_requirements_test
    ON test_resource_requirements(diagnostic_test_id);

-- 5. Test packages
CREATE TABLE test_packages (
                               id BIGINT AUTO_INCREMENT PRIMARY KEY,
                               package_code VARCHAR(50) NOT NULL,
                               name VARCHAR(150) NOT NULL,
                               description TEXT,
                               price DECIMAL(10,2) NOT NULL,
                               active BOOLEAN NOT NULL DEFAULT TRUE,
                               created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                               updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                   ON UPDATE CURRENT_TIMESTAMP,

                               CONSTRAINT uk_test_packages_code UNIQUE (package_code),

                               CONSTRAINT chk_test_packages_price
                                   CHECK (price >= 0)
);

-- 6. Tests included in packages
CREATE TABLE test_package_items (
                                    id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                    package_id BIGINT NOT NULL,
                                    diagnostic_test_id BIGINT NOT NULL,
                                    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

                                    CONSTRAINT fk_test_package_items_package
                                        FOREIGN KEY (package_id)
                                            REFERENCES test_packages(id),

                                    CONSTRAINT fk_test_package_items_test
                                        FOREIGN KEY (diagnostic_test_id)
                                            REFERENCES diagnostic_tests(id),

                                    CONSTRAINT uk_test_package_items
                                        UNIQUE (package_id, diagnostic_test_id)
);

CREATE INDEX idx_test_package_items_test
    ON test_package_items(diagnostic_test_id);
