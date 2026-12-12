CREATE TABLE appointment_slots (
                                   id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                   slot_date DATE NOT NULL,
                                   start_time TIME NOT NULL,
                                   end_time TIME NOT NULL,
                                   capacity INT NOT NULL,
                                   reserved_count INT NOT NULL DEFAULT 0,
                                   status VARCHAR(30) NOT NULL DEFAULT 'AVAILABLE',
                                   created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                   updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                       ON UPDATE CURRENT_TIMESTAMP,
                                   CONSTRAINT uk_appointment_slot
                                       UNIQUE (slot_date, start_time, end_time),
                                   CONSTRAINT chk_slot_capacity CHECK (capacity > 0),
                                   CONSTRAINT chk_slot_reserved CHECK (
                                       reserved_count >= 0 AND reserved_count <= capacity
                                       ),
                                   INDEX idx_slots_date_status (slot_date, status)
);

CREATE TABLE appointments (
                              id BIGINT AUTO_INCREMENT PRIMARY KEY,
                              appointment_reference VARCHAR(50) NOT NULL,
                              order_id BIGINT NOT NULL,
                              patient_profile_id CHAR(36) NOT NULL,
                              slot_id BIGINT NOT NULL,
                              appointment_date DATE NOT NULL,
                              status VARCHAR(30) NOT NULL DEFAULT 'CONFIRMED',
                              scheduled_arrival_time DATETIME NOT NULL,
                              cancellation_reason VARCHAR(500),
                              created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                              updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                                  ON UPDATE CURRENT_TIMESTAMP,
                              CONSTRAINT uk_appointment_reference UNIQUE (appointment_reference),
                              CONSTRAINT fk_appointment_slot
                                  FOREIGN KEY (slot_id) REFERENCES appointment_slots(id),
                              INDEX idx_appointment_order (order_id),
                              INDEX idx_appointment_patient (patient_profile_id),
                              INDEX idx_appointment_date_status (appointment_date, status),
                              INDEX idx_appointment_slot (slot_id)
);

CREATE TABLE machines (
                          id BIGINT AUTO_INCREMENT PRIMARY KEY,
                          machine_code VARCHAR(50) NOT NULL,
                          machine_name VARCHAR(150) NOT NULL,
                          machine_type VARCHAR(100) NOT NULL,
                          department VARCHAR(100),
                          status VARCHAR(30) NOT NULL DEFAULT 'AVAILABLE',
                          active BOOLEAN NOT NULL DEFAULT TRUE,
                          created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                          updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
                              ON UPDATE CURRENT_TIMESTAMP,
                          CONSTRAINT uk_machine_code UNIQUE (machine_code),
                          INDEX idx_machine_type_status (machine_type, status)
);

CREATE TABLE machine_bookings (
                                  id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                  machine_id BIGINT NOT NULL,
                                  appointment_id BIGINT NOT NULL,
                                  start_time DATETIME NOT NULL,
                                  end_time DATETIME NOT NULL,
                                  status VARCHAR(30) NOT NULL DEFAULT 'RESERVED',
                                  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                  CONSTRAINT fk_machine_booking_machine
                                      FOREIGN KEY (machine_id) REFERENCES machines(id),
                                  CONSTRAINT fk_machine_booking_appointment
                                      FOREIGN KEY (appointment_id) REFERENCES appointments(id),
                                  CONSTRAINT chk_machine_booking_time CHECK (end_time > start_time),
                                  INDEX idx_machine_booking_schedule (machine_id, start_time, end_time),
                                  INDEX idx_machine_booking_appointment (appointment_id)
);

CREATE TABLE appointment_resources (
                                       id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                       appointment_id BIGINT NOT NULL,
                                       resource_type VARCHAR(50) NOT NULL,
                                       resource_reference_id BIGINT NOT NULL,
                                       status VARCHAR(30) NOT NULL DEFAULT 'RESERVED',
                                       created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                       CONSTRAINT fk_appointment_resource
                                           FOREIGN KEY (appointment_id) REFERENCES appointments(id),
                                       INDEX idx_appointment_resource (resource_type, resource_reference_id)
);

CREATE TABLE slot_capacity_history (
                                       id BIGINT AUTO_INCREMENT PRIMARY KEY,
                                       slot_id BIGINT NOT NULL,
                                       previous_capacity INT NOT NULL,
                                       new_capacity INT NOT NULL,
                                       previous_reserved_count INT NOT NULL,
                                       new_reserved_count INT NOT NULL,
                                       change_reason VARCHAR(500),
                                       changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
                                       CONSTRAINT fk_slot_capacity_history
                                           FOREIGN KEY (slot_id) REFERENCES appointment_slots(id),
                                       INDEX idx_capacity_history_slot (slot_id, changed_at)
);
