CREATE TABLE samples (
                         id BIGINT PRIMARY KEY AUTO_INCREMENT,
                         sample_code VARCHAR(100) NOT NULL UNIQUE,
                         order_id BIGINT NOT NULL,
                         patient_profile_id BIGINT NOT NULL,
                         sample_type VARCHAR(100) NOT NULL,
                         sample_status VARCHAR(30) NOT NULL DEFAULT 'COLLECTED',
                         collected_at TIMESTAMP NULL,
                         accepted_at TIMESTAMP NULL,
                         rejected_at TIMESTAMP NULL,
                         rejection_reason TEXT,
                         created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                             ON UPDATE CURRENT_TIMESTAMP,
                         INDEX idx_samples_order (order_id),
                         INDEX idx_samples_patient (patient_profile_id),
                         INDEX idx_samples_status (sample_status)
);

CREATE TABLE sample_barcodes (
                                 id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                 sample_id BIGINT NOT NULL,
                                 barcode_value VARCHAR(150) NOT NULL UNIQUE,
                                 generated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                 CONSTRAINT fk_barcode_sample
                                     FOREIGN KEY (sample_id) REFERENCES samples(id)
);

CREATE TABLE sample_collections (
                                    id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                    sample_id BIGINT NOT NULL,
                                    collected_by BIGINT NOT NULL,
                                    collection_location VARCHAR(255),
                                    collection_notes TEXT,
                                    collected_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                    CONSTRAINT fk_collection_sample
                                        FOREIGN KEY (sample_id) REFERENCES samples(id),
                                    INDEX idx_collection_staff (collected_by)
);

CREATE TABLE sample_rejections (
                                   id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                   sample_id BIGINT NOT NULL,
                                   rejected_by BIGINT NOT NULL,
                                   rejection_reason VARCHAR(500) NOT NULL,
                                   rejection_notes TEXT,
                                   rejected_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   CONSTRAINT fk_rejection_sample
                                       FOREIGN KEY (sample_id) REFERENCES samples(id)
);

CREATE TABLE test_executions (
                                 id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                 order_id BIGINT NOT NULL,
                                 order_item_id BIGINT NOT NULL,
                                 test_id BIGINT NOT NULL,
                                 sample_id BIGINT NULL,
                                 department VARCHAR(100),
                                 machine_id BIGINT NULL,
                                 execution_status VARCHAR(30) NOT NULL DEFAULT 'PENDING',
                                 started_at TIMESTAMP NULL,
                                 completed_at TIMESTAMP NULL,
                                 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                     ON UPDATE CURRENT_TIMESTAMP,
                                 CONSTRAINT fk_execution_sample
                                     FOREIGN KEY (sample_id) REFERENCES samples(id),
                                 INDEX idx_execution_order (order_id),
                                 INDEX idx_execution_status (execution_status)
);

CREATE TABLE test_execution_assignments (
                                            id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                            execution_id BIGINT NOT NULL,
                                            technician_id BIGINT NOT NULL,
                                            assigned_by BIGINT,
                                            assignment_status VARCHAR(30) NOT NULL DEFAULT 'ASSIGNED',
                                            assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                            CONSTRAINT fk_assignment_execution
                                                FOREIGN KEY (execution_id) REFERENCES test_executions(id),
                                            INDEX idx_assignment_technician (technician_id)
);

CREATE TABLE test_results (
                              id BIGINT PRIMARY KEY AUTO_INCREMENT,
                              execution_id BIGINT NOT NULL,
                              parameter_name VARCHAR(150) NOT NULL,
                              parameter_value VARCHAR(255),
                              unit VARCHAR(50),
                              reference_range VARCHAR(150),
                              result_flag VARCHAR(30),
                              entered_by BIGINT NOT NULL,
                              verified_by BIGINT NULL,
                              entered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              verified_at TIMESTAMP NULL,
                              CONSTRAINT fk_result_execution
                                  FOREIGN KEY (execution_id) REFERENCES test_executions(id),
                              INDEX idx_results_execution (execution_id)
);

CREATE TABLE lab_quality_checks (
                                    id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                    execution_id BIGINT NOT NULL,
                                    checked_by BIGINT NOT NULL,
                                    check_type VARCHAR(100) NOT NULL,
                                    check_result VARCHAR(30) NOT NULL,
                                    remarks TEXT,
                                    checked_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                    CONSTRAINT fk_quality_execution
                                        FOREIGN KEY (execution_id) REFERENCES test_executions(id),
                                    INDEX idx_quality_execution (execution_id)
);
