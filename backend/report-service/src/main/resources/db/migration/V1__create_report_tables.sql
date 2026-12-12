CREATE TABLE reports (
                         id BIGINT PRIMARY KEY AUTO_INCREMENT,
                         order_id BIGINT NOT NULL,
                         patient_profile_id BIGINT NOT NULL,
                         report_reference VARCHAR(100) NOT NULL UNIQUE,
                         report_type VARCHAR(50) NOT NULL,
                         report_status VARCHAR(30) NOT NULL DEFAULT 'DRAFT',
                         file_key VARCHAR(500),
                         current_version INT NOT NULL DEFAULT 1,
                         published_at TIMESTAMP NULL,
                         created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                         updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                             ON UPDATE CURRENT_TIMESTAMP,
                         INDEX idx_reports_order (order_id),
                         INDEX idx_reports_patient (patient_profile_id),
                         INDEX idx_reports_status (report_status)
);

CREATE TABLE report_items (
                              id BIGINT PRIMARY KEY AUTO_INCREMENT,
                              report_id BIGINT NOT NULL,
                              test_execution_id BIGINT NOT NULL,
                              test_name VARCHAR(255) NOT NULL,
                              result_summary TEXT,
                              abnormal BOOLEAN NOT NULL DEFAULT FALSE,
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              CONSTRAINT fk_report_item_report
                                  FOREIGN KEY (report_id) REFERENCES reports(id),
                              INDEX idx_report_items_execution (test_execution_id)
);

CREATE TABLE report_versions (
                                 id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                 report_id BIGINT NOT NULL,
                                 version_number INT NOT NULL,
                                 file_key VARCHAR(500) NOT NULL,
                                 change_reason VARCHAR(500),
                                 created_by BIGINT NOT NULL,
                                 created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                 CONSTRAINT fk_report_version_report
                                     FOREIGN KEY (report_id) REFERENCES reports(id),
                                 CONSTRAINT uk_report_version UNIQUE (report_id, version_number)
);

CREATE TABLE report_approvals (
                                  id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                  report_id BIGINT NOT NULL,
                                  version_number INT NOT NULL,
                                  pathologist_id BIGINT NOT NULL,
                                  decision VARCHAR(30) NOT NULL,
                                  comments TEXT,
                                  approved_at TIMESTAMP NULL,
                                  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                  CONSTRAINT fk_report_approval_report
                                      FOREIGN KEY (report_id) REFERENCES reports(id),
                                  INDEX idx_approval_report_version (report_id, version_number)
);

CREATE TABLE report_publications (
                                     id BIGINT PRIMARY KEY AUTO_INCREMENT,
                                     report_id BIGINT NOT NULL,
                                     version_number INT NOT NULL,
                                     published_by BIGINT NOT NULL,
                                     access_token_hash VARCHAR(255),
                                     published_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                     revoked_at TIMESTAMP NULL,
                                     CONSTRAINT fk_report_publication_report
                                         FOREIGN KEY (report_id) REFERENCES reports(id),
                                     INDEX idx_publication_report (report_id),
                                     INDEX idx_publication_token (access_token_hash)
);
