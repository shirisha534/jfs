-- ====================================================================
-- SMART QUEUE AND WAIT-TIME ESTIMATOR
-- Complete Database Initialization Script (MySQL 5.7+ / 8.x)
-- ====================================================================

CREATE DATABASE IF NOT EXISTS smart_queue_db 
CHARACTER SET utf8mb4 
COLLATE utf8mb4_unicode_ci;

USE smart_queue_db;

-- --------------------------------------------------------------------
-- Drop Existing Tables (Reverse Dependency Order)
-- --------------------------------------------------------------------
DROP TABLE IF EXISTS service_records;
DROP TABLE IF EXISTS tokens;
DROP TABLE IF EXISTS services;
DROP TABLE IF EXISTS users;

-- --------------------------------------------------------------------
-- 1. Table: users
-- Stores Admins, Staff Members, and Registered Customers
-- --------------------------------------------------------------------
CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    role ENUM('ADMIN', 'STAFF', 'CUSTOMER') NOT NULL DEFAULT 'CUSTOMER',
    phone VARCHAR(20) DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_user_email (email),
    INDEX idx_user_role (role)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 2. Table: services
-- Configurable Service Categories / Counters
-- --------------------------------------------------------------------
CREATE TABLE services (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL UNIQUE,
    service_code VARCHAR(10) NOT NULL UNIQUE,
    description VARCHAR(255) DEFAULT '',
    average_service_time INT NOT NULL DEFAULT 10, -- In minutes
    status ENUM('ACTIVE', 'INACTIVE') NOT NULL DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_service_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 3. Table: tokens
-- Core Queue Tokens preserving strict FIFO order
-- --------------------------------------------------------------------
CREATE TABLE tokens (
    token_id INT AUTO_INCREMENT PRIMARY KEY,
    token_number VARCHAR(30) NOT NULL UNIQUE,
    user_id INT NOT NULL,
    service_id INT NOT NULL,
    token_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    start_time TIMESTAMP NULL DEFAULT NULL,
    completed_at TIMESTAMP NULL DEFAULT NULL,
    status ENUM('WAITING', 'SERVING', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'WAITING',
    notes VARCHAR(255) DEFAULT '',
    CONSTRAINT fk_tokens_user FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE,
    CONSTRAINT fk_tokens_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE CASCADE,
    INDEX idx_tokens_date_status (token_date, status),
    INDEX idx_tokens_service_fifo (service_id, status, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 4. Table: service_records
-- Completed Service Records for Duration Tracking and Analytics
-- --------------------------------------------------------------------
CREATE TABLE service_records (
    record_id INT AUTO_INCREMENT PRIMARY KEY,
    token_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_service_time DECIMAL(6,2) NOT NULL, -- In minutes (e.g. 8.50)
    completion_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_records_token FOREIGN KEY (token_id) REFERENCES tokens(token_id) ON DELETE CASCADE,
    CONSTRAINT fk_records_service FOREIGN KEY (service_id) REFERENCES services(service_id) ON DELETE CASCADE,
    INDEX idx_records_service_date (service_id, completion_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================================
-- INITIAL SEED DATA FOR COLLEGE PROJECT DEMONSTRATION
-- ====================================================================

-- 1. Insert Initial Users
-- Passwords hashed using PBKDF2WithHmacSHA256 (format: iterations:salt:hash)
-- admin@smartqueue.com -> Admin@123
-- staff@smartqueue.com -> Staff@123
-- rahul@gmail.com      -> Customer@123
-- priya@gmail.com      -> Customer@123
-- amit@gmail.com       -> Customer@123
-- sneha@gmail.com      -> Customer@123
INSERT INTO users (user_id, name, email, password_hash, role, phone, created_at) VALUES
(1, 'Administrator', 'admin@smartqueue.com', '65536:fff7f6f75fe5a22272780af63cc07472:ef63815e7f5ca5e17271202a12c037f15501068e9ceb1fc23ff6573d3b284929', 'ADMIN', '9876543210', NOW()),
(2, 'Counter Staff Officer', 'staff@smartqueue.com', '65536:ef08ee293314d1f93a0e3578b111d550:34e4139c44e84d135f25947c72f700711e971d7bb72f4a227c7b9253210d6ec6', 'STAFF', '9876543211', NOW()),
(3, 'Rahul Sharma', 'rahul@gmail.com', '65536:f98a4184880c4788b8b04b8f14c7e834:46f659d7c454bbde2ad0745b5d4217d39445baaf067a07256921a3f3a960f1d1', 'CUSTOMER', '9812345671', NOW()),
(4, 'Priya Patel', 'priya@gmail.com', '65536:f98a4184880c4788b8b04b8f14c7e834:46f659d7c454bbde2ad0745b5d4217d39445baaf067a07256921a3f3a960f1d1', 'CUSTOMER', '9812345672', NOW()),
(5, 'Amit Verma', 'amit@gmail.com', '65536:f98a4184880c4788b8b04b8f14c7e834:46f659d7c454bbde2ad0745b5d4217d39445baaf067a07256921a3f3a960f1d1', 'CUSTOMER', '9812345673', NOW()),
(6, 'Sneha Rao', 'sneha@gmail.com', '65536:f98a4184880c4788b8b04b8f14c7e834:46f659d7c454bbde2ad0745b5d4217d39445baaf067a07256921a3f3a960f1d1', 'CUSTOMER', '9812345674', NOW());

-- 2. Insert Service Categories
INSERT INTO services (service_id, service_name, service_code, description, average_service_time, status, created_at) VALUES
(1, 'Customer Support & Helpdesk', 'CS', 'General account assistance, dispute resolution, and queries.', 10, 'ACTIVE', NOW()),
(2, 'Account Opening & KYC', 'ACC', 'New savings, current account verification, and document submission.', 15, 'ACTIVE', NOW()),
(3, 'Bill Payments & Cashier', 'BILL', 'Deposit, cash withdrawal, and utility bill processing.', 5, 'ACTIVE', NOW()),
(4, 'Technical & Portal Assistance', 'TECH', 'Internet banking setup, password reset, and mobile app support.', 12, 'ACTIVE', NOW());

-- 3. Insert Sample Completed Tokens & Service Records (Establishes Historical Baseline)
INSERT INTO tokens (token_id, token_number, user_id, service_id, token_date, created_at, start_time, completed_at, status, notes) VALUES
(1, 'CS-100', 3, 1, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 45 MINUTE), DATE_SUB(NOW(), INTERVAL 40 MINUTE), DATE_SUB(NOW(), INTERVAL 31 MINUTE), 'COMPLETED', 'Inquiry completed'),
(2, 'ACC-100', 4, 2, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 50 MINUTE), DATE_SUB(NOW(), INTERVAL 45 MINUTE), DATE_SUB(NOW(), INTERVAL 28 MINUTE), 'COMPLETED', 'KYC verified'),
(3, 'BILL-100', 5, 3, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 35 MINUTE), DATE_SUB(NOW(), INTERVAL 30 MINUTE), DATE_SUB(NOW(), INTERVAL 24 MINUTE), 'COMPLETED', 'Cash deposit receipt');

INSERT INTO service_records (record_id, token_id, service_id, actual_service_time, completion_date) VALUES
(1, 1, 1, 9.00, DATE_SUB(NOW(), INTERVAL 31 MINUTE)),
(2, 2, 2, 17.00, DATE_SUB(NOW(), INTERVAL 28 MINUTE)),
(3, 3, 3, 6.00, DATE_SUB(NOW(), INTERVAL 24 MINUTE));

-- 4. Insert Active Tokens in Queue (Ready for FIFO Demonstration)
-- Token 4: Priya Patel (Currently at Counter for CS)
-- Token 5: Rahul Sharma (Waiting #1 for CS)
-- Token 6: Amit Verma   (Waiting #2 for CS)
-- Token 7: Sneha Rao    (Waiting #3 for CS)
INSERT INTO tokens (token_id, token_number, user_id, service_id, token_date, created_at, start_time, completed_at, status, notes) VALUES
(4, 'CS-101', 4, 1, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 20 MINUTE), DATE_SUB(NOW(), INTERVAL 5 MINUTE), NULL, 'SERVING', 'General consultation'),
(5, 'CS-102', 3, 1, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 15 MINUTE), NULL, NULL, 'WAITING', 'Card re-issuance request'),
(6, 'CS-103', 5, 1, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 10 MINUTE), NULL, NULL, 'WAITING', 'Address update submission'),
(7, 'CS-104', 6, 1, CURRENT_DATE(), DATE_SUB(NOW(), INTERVAL 5 MINUTE), NULL, NULL, 'WAITING', 'Statement inquiry');

-- Commit transaction
COMMIT;
