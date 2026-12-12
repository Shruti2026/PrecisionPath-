CREATE TABLE daily_queues (
                              id BIGINT AUTO_INCREMENT PRIMARY KEY,
                              queue_date DATE NOT NULL,
                              last_token_number INT NOT NULL DEFAULT 0,
                              current_token_number INT NOT NULL DEFAULT 0,
                              status VARCHAR(30) NOT NULL DEFAULT 'ACTIVE',
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                  ON UPDATE CURRENT_TIMESTAMP,
                              CONSTRAINT uk_daily_queue_date UNIQUE (queue_date),
                              CONSTRAINT chk_queue_token_numbers CHECK (
                                  last_token_number >= 0
                                      AND current_token_number >= 0
                                      AND current_token_number <= last_token_number
                                  )
);

CREATE TABLE queue_tokens (
                              id BIGINT AUTO_INCREMENT PRIMARY KEY,
                              appointment_id BIGINT NOT NULL,
                              patient_profile_id CHAR(36) NOT NULL,
                              queue_date DATE NOT NULL,
                              token_number INT NOT NULL,
                              token_code VARCHAR(30) NOT NULL,
                              status VARCHAR(30) NOT NULL DEFAULT 'WAITING',
                              checked_in_at TIMESTAMP NULL,
                              called_at TIMESTAMP NULL,
                              completed_at TIMESTAMP NULL,
                              estimated_wait_minutes INT,
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              CONSTRAINT uk_queue_date_token
                                  UNIQUE (queue_date, token_number),
                              CONSTRAINT uk_queue_token_code UNIQUE (token_code),
                              INDEX idx_queue_status_date (queue_date, status),
                              INDEX idx_queue_appointment (appointment_id),
                              INDEX idx_queue_patient (patient_profile_id)
);

CREATE TABLE technicians (
                             id BIGINT AUTO_INCREMENT PRIMARY KEY,
                             employee_code VARCHAR(50) NOT NULL,
                             full_name VARCHAR(150) NOT NULL,
                             department VARCHAR(100),
                             status VARCHAR(30) NOT NULL DEFAULT 'AVAILABLE',
                             active BOOLEAN NOT NULL DEFAULT TRUE,
                             created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                             updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                 ON UPDATE CURRENT_TIMESTAMP,
                             CONSTRAINT uk_technician_employee UNIQUE (employee_code),
                             INDEX idx_technician_department (department, status)
);

CREATE TABLE technician_skills (
                                   id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   technician_id BIGINT NOT NULL,
                                   skill_name VARCHAR(100) NOT NULL,
                                   proficiency_level VARCHAR(30),
                                   created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   CONSTRAINT fk_technician_skill
                                       FOREIGN KEY (technician_id) REFERENCES technicians(id),
                                   CONSTRAINT uk_technician_skill
                                       UNIQUE (technician_id, skill_name)
);

CREATE TABLE technician_shifts (
                                   id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   technician_id BIGINT NOT NULL,
                                   shift_date DATE NOT NULL,
                                   start_time TIME NOT NULL,
                                   end_time TIME NOT NULL,
                                   status VARCHAR(30) NOT NULL DEFAULT 'SCHEDULED',
                                   CONSTRAINT fk_technician_shift
                                       FOREIGN KEY (technician_id) REFERENCES technicians(id),
                                   CONSTRAINT chk_technician_shift_time CHECK (end_time > start_time),
                                   INDEX idx_technician_shift_date (shift_date, technician_id)
);

CREATE TABLE technician_assignments (
                                        id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                        technician_id BIGINT NOT NULL,
                                        appointment_id BIGINT NOT NULL,
                                        queue_token_id BIGINT,
                                        assigned_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                        status VARCHAR(30) NOT NULL DEFAULT 'ASSIGNED',
                                        CONSTRAINT fk_assignment_technician
                                            FOREIGN KEY (technician_id) REFERENCES technicians(id),
                                        CONSTRAINT fk_assignment_token
                                            FOREIGN KEY (queue_token_id) REFERENCES queue_tokens(id),
                                        INDEX idx_assignment_appointment (appointment_id),
                                        INDEX idx_assignment_technician (technician_id, status)
);

CREATE TABLE queue_events (
                              id BIGINT AUTO_INCREMENT PRIMARY KEY,
                              queue_token_id BIGINT NOT NULL,
                              previous_status VARCHAR(30),
                              new_status VARCHAR(30) NOT NULL,
                              event_description VARCHAR(500),
                              changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              CONSTRAINT fk_queue_event_token
                                  FOREIGN KEY (queue_token_id) REFERENCES queue_tokens(id),
                              INDEX idx_queue_event_token (queue_token_id, changed_at)
);

CREATE TABLE machine_queue_entries (
                                       id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                       machine_id BIGINT NOT NULL,
                                       queue_token_id BIGINT NOT NULL,
                                       appointment_id BIGINT NOT NULL,
                                       queue_position INT NOT NULL,
                                       status VARCHAR(30) NOT NULL DEFAULT 'WAITING',
                                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                       CONSTRAINT fk_machine_queue_token
                                           FOREIGN KEY (queue_token_id) REFERENCES queue_tokens(id),
                                       CONSTRAINT uk_machine_queue_position
                                           UNIQUE (machine_id, queue_position),
                                       INDEX idx_machine_queue_status (machine_id, status)
);
