USE blood_bank_db;

-- Step 1: Fix the broken trigger (drop and recreate with the bug fixed)
DROP TRIGGER IF EXISTS after_request_fulfilled;

CREATE TRIGGER after_request_fulfilled
AFTER UPDATE ON blood_requests
FOR EACH ROW
BEGIN
    IF NEW.status = 'Fulfilled' AND OLD.status != 'Fulfilled' THEN
        UPDATE blood_inventory
        SET units_available = units_available - NEW.units_requested
        WHERE blood_bank_id = NEW.blood_bank_id
          AND blood_type = NEW.blood_type
          AND component_type = NEW.component_type;
    END IF;
END;

-- Step 2: Insert all seed data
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
(1,'A+','Whole Blood',25,DATE_ADD(NOW(),INTERVAL 30 DAY),5),
(1,'A-','Whole Blood',8,DATE_ADD(NOW(),INTERVAL 25 DAY),5),
(1,'B+','Whole Blood',30,DATE_ADD(NOW(),INTERVAL 35 DAY),5),
(1,'B-','Whole Blood',4,DATE_ADD(NOW(),INTERVAL 20 DAY),5),
(1,'AB+','Whole Blood',12,DATE_ADD(NOW(),INTERVAL 40 DAY),5),
(1,'AB-','Whole Blood',3,DATE_ADD(NOW(),INTERVAL 15 DAY),3),
(1,'O+','Whole Blood',40,DATE_ADD(NOW(),INTERVAL 42 DAY),10),
(1,'O-','Whole Blood',6,DATE_ADD(NOW(),INTERVAL 28 DAY),8),
(2,'A+','Whole Blood',18,DATE_ADD(NOW(),INTERVAL 30 DAY),5),
(2,'B+','Whole Blood',22,DATE_ADD(NOW(),INTERVAL 35 DAY),5),
(2,'O+','Whole Blood',35,DATE_ADD(NOW(),INTERVAL 42 DAY),10),
(3,'A+','Platelets',10,DATE_ADD(NOW(),INTERVAL 5 DAY),3),
(3,'O+','Plasma',15,DATE_ADD(NOW(),INTERVAL 365 DAY),5);

INSERT INTO donations (donor_id, blood_bank_id, donation_date, blood_type, component_type, units_donated, status) VALUES
(1,1,'2024-10-01 10:30:00','O+','Whole Blood',1,'Completed'),
(2,1,'2024-08-15 11:00:00','A+','Whole Blood',1,'Completed'),
(3,2,'2024-09-20 14:00:00','B+','Whole Blood',1,'Completed'),
(4,1,'2024-07-05 09:30:00','AB+','Whole Blood',1,'Completed'),
(5,3,'2024-11-01 16:00:00','O-','Whole Blood',1,'Completed');

INSERT INTO blood_requests (recipient_id, blood_bank_id, blood_type, units_requested, urgency_level, required_by_date, status) VALUES
(1,1,'O+',2,'Urgent',DATE_ADD(NOW(),INTERVAL 2 DAY),'Pending'),
(2,1,'A+',1,'Normal',DATE_ADD(NOW(),INTERVAL 7 DAY),'Approved'),
(3,2,'B+',3,'Critical',DATE_ADD(NOW(),INTERVAL 1 DAY),'Pending');

-- Step 3: Verify
SELECT 'blood_banks' as tbl, COUNT(*) as rows FROM blood_banks
UNION SELECT 'users', COUNT(*) FROM users
UNION SELECT 'donors', COUNT(*) FROM donors
UNION SELECT 'recipients', COUNT(*) FROM recipients
UNION SELECT 'blood_inventory', COUNT(*) FROM blood_inventory;