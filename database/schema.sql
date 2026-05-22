-- ============================================================
-- BLOOD BANK DONATION MANAGEMENT SYSTEM
-- MySQL Database Schema
-- ============================================================

CREATE DATABASE IF NOT EXISTS blood_bank_db;
USE blood_bank_db;

-- ============================================================
-- BLOOD BANKS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS blood_banks (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    license_number VARCHAR(50) UNIQUE NOT NULL,
    operating_hours VARCHAR(100) DEFAULT '9:00 AM - 5:00 PM',
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- DONORS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS donors (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    address TEXT,
    city VARCHAR(100),
    weight_kg DECIMAL(5,2),
    hemoglobin_level DECIMAL(4,2),
    is_eligible BOOLEAN DEFAULT TRUE,
    last_donation_date DATE,
    total_donations INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- RECIPIENTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS recipients (
    id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(80) NOT NULL,
    last_name VARCHAR(80) NOT NULL,
    email VARCHAR(100),
    phone VARCHAR(20) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender ENUM('Male', 'Female', 'Other') NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    hospital_name VARCHAR(150),
    doctor_name VARCHAR(150),
    medical_condition TEXT,
    urgency_level ENUM('Normal', 'Urgent', 'Critical') DEFAULT 'Normal',
    units_required INT DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- BLOOD INVENTORY TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS blood_inventory (
    id INT AUTO_INCREMENT PRIMARY KEY,
    blood_bank_id INT NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    component_type ENUM('Whole Blood', 'Red Blood Cells', 'Plasma', 'Platelets', 'Cryoprecipitate') DEFAULT 'Whole Blood',
    units_available INT DEFAULT 0,
    units_reserved INT DEFAULT 0,
    expiry_date DATE,
    minimum_threshold INT DEFAULT 5,
    last_updated TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (blood_bank_id) REFERENCES blood_banks(id) ON DELETE CASCADE,
    UNIQUE KEY unique_inventory (blood_bank_id, blood_type, component_type)
);

-- ============================================================
-- DONATIONS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS donations (
    id INT AUTO_INCREMENT PRIMARY KEY,
    donor_id INT NOT NULL,
    blood_bank_id INT NOT NULL,
    donation_date DATETIME NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    component_type ENUM('Whole Blood', 'Red Blood Cells', 'Plasma', 'Platelets', 'Cryoprecipitate') DEFAULT 'Whole Blood',
    units_donated INT DEFAULT 1,
    volume_ml INT DEFAULT 450,
    hemoglobin_at_donation DECIMAL(4,2),
    blood_pressure VARCHAR(20),
    pulse INT,
    temperature DECIMAL(4,1),
    status ENUM('Scheduled', 'Completed', 'Cancelled', 'Deferred') DEFAULT 'Scheduled',
    staff_notes TEXT,
    certificate_issued BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (donor_id) REFERENCES donors(id) ON DELETE CASCADE,
    FOREIGN KEY (blood_bank_id) REFERENCES blood_banks(id) ON DELETE CASCADE
);

-- ============================================================
-- BLOOD REQUESTS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS blood_requests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    recipient_id INT NOT NULL,
    blood_bank_id INT NOT NULL,
    blood_type ENUM('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-') NOT NULL,
    component_type ENUM('Whole Blood', 'Red Blood Cells', 'Plasma', 'Platelets', 'Cryoprecipitate') DEFAULT 'Whole Blood',
    units_requested INT DEFAULT 1,
    units_fulfilled INT DEFAULT 0,
    urgency_level ENUM('Normal', 'Urgent', 'Critical') DEFAULT 'Normal',
    request_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    required_by_date DATE,
    status ENUM('Pending', 'Approved', 'Fulfilled', 'Partially Fulfilled', 'Rejected', 'Cancelled') DEFAULT 'Pending',
    rejection_reason TEXT,
    approved_by VARCHAR(100),
    fulfilled_date DATETIME,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (recipient_id) REFERENCES recipients(id) ON DELETE CASCADE,
    FOREIGN KEY (blood_bank_id) REFERENCES blood_banks(id) ON DELETE CASCADE
);

-- ============================================================
-- STAFF / USERS TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(80) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    full_name VARCHAR(150) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    role ENUM('Admin', 'Staff', 'Doctor', 'Viewer') DEFAULT 'Staff',
    blood_bank_id INT,
    is_active BOOLEAN DEFAULT TRUE,
    last_login TIMESTAMP,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (blood_bank_id) REFERENCES blood_banks(id) ON DELETE SET NULL
);

-- ============================================================
-- AUDIT LOG TABLE
-- ============================================================
CREATE TABLE IF NOT EXISTS audit_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    table_name VARCHAR(100),
    record_id INT,
    old_values JSON,
    new_values JSON,
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- ============================================================
-- TRIGGERS: Auto-update inventory on donation completion
-- ============================================================
DELIMITER $$

CREATE TRIGGER after_donation_complete
AFTER UPDATE ON donations
FOR EACH ROW
BEGIN
    IF NEW.status = 'Completed' AND OLD.status != 'Completed' THEN
        INSERT INTO blood_inventory (blood_bank_id, blood_type, component_type, units_available, expiry_date)
        VALUES (NEW.blood_bank_id, NEW.blood_type, NEW.component_type, NEW.units_donated, DATE_ADD(NOW(), INTERVAL 42 DAY))
        ON DUPLICATE KEY UPDATE
            units_available = units_available + NEW.units_donated;

        UPDATE donors
        SET total_donations = total_donations + 1,
            last_donation_date = DATE(NEW.donation_date)
        WHERE id = NEW.donor_id;
    END IF;
END$$

-- Trigger: Auto-reduce inventory on fulfilled request
CREATE TRIGGER after_request_fulfilled
AFTER UPDATE ON blood_requests
FOR EACH ROW
BEGIN
    IF NEW.status = 'Fulfilled' AND OLD.status != 'Fulfilled' THEN
        UPDATE blood_inventory
        SET units_available = units_available - NEW.units_requested,
            units_reserved = units_reserved - NEW.units_reserved
        WHERE blood_bank_id = NEW.blood_bank_id
          AND blood_type = NEW.blood_type
          AND component_type = NEW.component_type;
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- STORED PROCEDURES
-- ============================================================
DELIMITER $$

-- Get full inventory summary across all blood banks
CREATE PROCEDURE GetInventorySummary()
BEGIN
    SELECT
        bb.name AS blood_bank_name,
        bb.city,
        bi.blood_type,
        bi.component_type,
        bi.units_available,
        bi.units_reserved,
        (bi.units_available - bi.units_reserved) AS units_free,
        bi.expiry_date,
        bi.minimum_threshold,
        CASE
            WHEN (bi.units_available - bi.units_reserved) <= 0 THEN 'Out of Stock'
            WHEN (bi.units_available - bi.units_reserved) <= bi.minimum_threshold THEN 'Critical'
            WHEN (bi.units_available - bi.units_reserved) <= bi.minimum_threshold * 2 THEN 'Low'
            ELSE 'Adequate'
        END AS stock_status
    FROM blood_inventory bi
    JOIN blood_banks bb ON bi.blood_bank_id = bb.id
    ORDER BY bb.name, bi.blood_type;
END$$

-- Check donor eligibility (90-day rule)
CREATE PROCEDURE CheckDonorEligibility(IN donor_id INT)
BEGIN
    SELECT
        d.id,
        CONCAT(d.first_name, ' ', d.last_name) AS full_name,
        d.blood_type,
        d.last_donation_date,
        d.total_donations,
        CASE
            WHEN d.last_donation_date IS NULL THEN TRUE
            WHEN DATEDIFF(CURDATE(), d.last_donation_date) >= 90 THEN TRUE
            ELSE FALSE
        END AS is_eligible,
        CASE
            WHEN d.last_donation_date IS NOT NULL AND DATEDIFF(CURDATE(), d.last_donation_date) < 90
            THEN 90 - DATEDIFF(CURDATE(), d.last_donation_date)
            ELSE 0
        END AS days_until_eligible
    FROM donors d
    WHERE d.id = donor_id;
END$$

DELIMITER ;

-- ============================================================
-- VIEWS
-- ============================================================

CREATE OR REPLACE VIEW v_donation_summary AS
SELECT
    d.id AS donation_id,
    CONCAT(dn.first_name, ' ', dn.last_name) AS donor_name,
    dn.blood_type,
    bb.name AS blood_bank,
    d.donation_date,
    d.units_donated,
    d.status,
    d.component_type
FROM donations d
JOIN donors dn ON d.donor_id = dn.id
JOIN blood_banks bb ON d.blood_bank_id = bb.id;

CREATE OR REPLACE VIEW v_pending_requests AS
SELECT
    br.id AS request_id,
    CONCAT(r.first_name, ' ', r.last_name) AS recipient_name,
    r.blood_type,
    br.units_requested,
    br.urgency_level,
    br.request_date,
    br.required_by_date,
    bb.name AS blood_bank,
    br.status
FROM blood_requests br
JOIN recipients r ON br.recipient_id = r.id
JOIN blood_banks bb ON br.blood_bank_id = bb.id
WHERE br.status IN ('Pending', 'Approved');

-- ============================================================
-- SEED DATA
-- ============================================================

INSERT INTO blood_banks (name, address, city, phone, email, license_number) VALUES
('City Central Blood Bank', '12 MG Road, Sector 5', 'Delhi', '011-23456789', 'central@citybloodbank.com', 'BB-DL-001'),
('LifeLine Blood Center', '45 Park Street, Laxmi Nagar', 'Delhi', '011-98765432', 'lifeline@bloodcenter.com', 'BB-DL-002'),
('Metro Blood Services', '8 Ring Road, Connaught Place', 'Delhi', '011-11223344', 'metro@bloodservices.com', 'BB-DL-003');

INSERT INTO users (username, password_hash, full_name, email, role, blood_bank_id) VALUES
('admin', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'System Administrator', 'admin@bloodbank.com', 'Admin', 1),
('staff1', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Priya Sharma', 'priya@bloodbank.com', 'Staff', 1),
('doctor1', '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Dr. Arjun Mehta', 'arjun@bloodbank.com', 'Doctor', 2);

INSERT INTO donors (first_name, last_name, email, phone, date_of_birth, gender, blood_type, city, weight_kg, total_donations, last_donation_date) VALUES
('Rahul', 'Verma', 'rahul.v@email.com', '9876543210', '1990-05-15', 'Male', 'O+', 'Delhi', 72.5, 5, '2024-10-01'),
('Priya', 'Singh', 'priya.s@email.com', '9876543211', '1995-08-22', 'Female', 'A+', 'Delhi', 58.0, 2, '2024-08-15'),
('Amit', 'Kumar', 'amit.k@email.com', '9876543212', '1988-03-10', 'Male', 'B+', 'Delhi', 80.0, 8, '2024-09-20'),
('Sneha', 'Patel', 'sneha.p@email.com', '9876543213', '1993-11-30', 'Female', 'AB+', 'Delhi', 55.0, 3, '2024-07-05'),
('Vikram', 'Joshi', 'vikram.j@email.com', '9876543214', '1985-07-18', 'Male', 'O-', 'Delhi', 75.0, 12, '2024-11-01');

INSERT INTO recipients (first_name, last_name, phone, date_of_birth, gender, blood_type, hospital_name, doctor_name, urgency_level, units_required) VALUES
('Suresh', 'Nair', '9811234567', '1970-02-14', 'Male', 'O+', 'AIIMS Delhi', 'Dr. R. Kapoor', 'Urgent', 2),
('Meena', 'Gupta', '9822345678', '1985-06-25', 'Female', 'A+', 'Safdarjung Hospital', 'Dr. S. Malhotra', 'Normal', 1),
('Rohan', 'Das', '9833456789', '2000-09-12', 'Male', 'B+', 'Ram Manohar Lohia Hospital', 'Dr. P. Singh', 'Critical', 3);

INSERT INTO blood_inventory (blood_bank_id, blood_type, component_type, units_available, expiry_date, minimum_threshold) VALUES
(1, 'A+', 'Whole Blood', 25, DATE_ADD(NOW(), INTERVAL 30 DAY), 5),
(1, 'A-', 'Whole Blood', 8, DATE_ADD(NOW(), INTERVAL 25 DAY), 5),
(1, 'B+', 'Whole Blood', 30, DATE_ADD(NOW(), INTERVAL 35 DAY), 5),
(1, 'B-', 'Whole Blood', 4, DATE_ADD(NOW(), INTERVAL 20 DAY), 5),
(1, 'AB+', 'Whole Blood', 12, DATE_ADD(NOW(), INTERVAL 40 DAY), 5),
(1, 'AB-', 'Whole Blood', 3, DATE_ADD(NOW(), INTERVAL 15 DAY), 3),
(1, 'O+', 'Whole Blood', 40, DATE_ADD(NOW(), INTERVAL 42 DAY), 10),
(1, 'O-', 'Whole Blood', 6, DATE_ADD(NOW(), INTERVAL 28 DAY), 8),
(2, 'A+', 'Whole Blood', 18, DATE_ADD(NOW(), INTERVAL 30 DAY), 5),
(2, 'B+', 'Whole Blood', 22, DATE_ADD(NOW(), INTERVAL 35 DAY), 5),
(2, 'O+', 'Whole Blood', 35, DATE_ADD(NOW(), INTERVAL 42 DAY), 10),
(3, 'A+', 'Platelets', 10, DATE_ADD(NOW(), INTERVAL 5 DAY), 3),
(3, 'O+', 'Plasma', 15, DATE_ADD(NOW(), INTERVAL 365 DAY), 5);

INSERT INTO donations (donor_id, blood_bank_id, donation_date, blood_type, component_type, units_donated, status) VALUES
(1, 1, '2024-10-01 10:30:00', 'O+', 'Whole Blood', 1, 'Completed'),
(2, 1, '2024-08-15 11:00:00', 'A+', 'Whole Blood', 1, 'Completed'),
(3, 2, '2024-09-20 14:00:00', 'B+', 'Whole Blood', 1, 'Completed'),
(4, 1, '2024-07-05 09:30:00', 'AB+', 'Whole Blood', 1, 'Completed'),
(5, 3, '2024-11-01 16:00:00', 'O-', 'Whole Blood', 1, 'Completed');

INSERT INTO blood_requests (recipient_id, blood_bank_id, blood_type, units_requested, urgency_level, required_by_date, status) VALUES
(1, 1, 'O+', 2, 'Urgent', DATE_ADD(NOW(), INTERVAL 2 DAY), 'Pending'),
(2, 1, 'A+', 1, 'Normal', DATE_ADD(NOW(), INTERVAL 7 DAY), 'Approved'),
(3, 2, 'B+', 3, 'Critical', DATE_ADD(NOW(), INTERVAL 1 DAY), 'Pending');
