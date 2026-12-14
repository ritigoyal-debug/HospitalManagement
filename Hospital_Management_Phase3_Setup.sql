-- HOSPITAL MANAGEMENT SYSTEM - PHASE 3 DATABASE SETUP
-- Based on the user's Phase 3 PDF (MySQL 8.0+).
-- Run this script ONCE in MySQL Workbench on a fresh database.
-- It creates the database, all 18 tables, and sample data for Phase 4 testing.

CREATE DATABASE IF NOT EXISTS hospital_phase3;

USE hospital_phase3;

-- 1. MASTER TABLES
CREATE TABLE IF NOT EXISTS Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL UNIQUE,
    Floor_Location VARCHAR(40),
    HOD_Name VARCHAR(100),
    Contact_Extension VARCHAR(15)
);

CREATE TABLE Doctor (
    Doctor_ID INT PRIMARY KEY,
    Department_ID INT NOT NULL,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Specialization VARCHAR(100) NOT NULL,
    Contact_Number VARCHAR(20),
    Consultation_Fee DECIMAL(10,2) NOT NULL CHECK (Consultation_Fee > 0),
    Joining_Date DATE NOT NULL,
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
);

CREATE TABLE Doctor_Qualification (
    Doctor_ID INT NOT NULL,
    Qualification VARCHAR(100) NOT NULL,
    PRIMARY KEY (Doctor_ID, Qualification),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Patient (
    Patient_ID INT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Date_of_Birth DATE NOT NULL,
    Gender VARCHAR(15) NOT NULL,
    Blood_Group VARCHAR(5),
    Street VARCHAR(120),
    City VARCHAR(80),
    Pincode VARCHAR(10),
    Registration_Date DATE NOT NULL,
    Guardian_Name VARCHAR(120)
);

CREATE TABLE Patient_Contact (
    Patient_ID INT NOT NULL,
    Contact_Number VARCHAR(20) NOT NULL,
    PRIMARY KEY (Patient_ID, Contact_Number),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Ward (
    Ward_ID INT PRIMARY KEY,
    Ward_Name VARCHAR(80) NOT NULL UNIQUE,
    Ward_Type VARCHAR(20) NOT NULL,
    Floor_Number INT NOT NULL,
    Total_Bed_Capacity INT NOT NULL CHECK (Total_Bed_Capacity > 0),
    Head_Doctor_ID INT NOT NULL UNIQUE,
    FOREIGN KEY (Head_Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Bed (
    Ward_ID INT NOT NULL,
    Bed_Number VARCHAR(10) NOT NULL,
    Bed_Status VARCHAR(25) NOT NULL DEFAULT 'Vacant',
    Bed_Charge_Per_Day DECIMAL(10,2) NOT NULL CHECK (Bed_Charge_Per_Day >= 0),
    PRIMARY KEY (Ward_ID, Bed_Number),
    FOREIGN KEY (Ward_ID) REFERENCES Ward(Ward_ID)
);

-- 2. OPD AND IPD TRANSACTION TABLES
CREATE TABLE Appointment (
    Appointment_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Appointment_Date DATE NOT NULL,
    Appointment_Time TIME NOT NULL,
    Reason_for_Visit VARCHAR(250),
    Status VARCHAR(20) NOT NULL DEFAULT 'Scheduled',
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Admission (
    Admission_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Supervising_Doctor_ID INT NOT NULL,
    Admission_Date DATE NOT NULL,
    Discharge_Date DATE,
    Admission_Type VARCHAR(15) NOT NULL,
    Diagnosis VARCHAR(250),
    CHECK (Discharge_Date IS NULL OR Discharge_Date > Admission_Date),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Supervising_Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Bed_Allotment (
    Allotment_ID INT AUTO_INCREMENT PRIMARY KEY,
    Ward_ID INT NOT NULL,
    Bed_Number VARCHAR(10) NOT NULL,
    Admission_ID INT NULL,
    Allotment_Date DATETIME NOT NULL,
    Vacated_Date DATETIME,

    CHECK (Vacated_Date IS NULL OR Vacated_Date > Allotment_Date),

    FOREIGN KEY (Ward_ID, Bed_Number)
        REFERENCES Bed(Ward_ID, Bed_Number),

    FOREIGN KEY (Admission_ID)
        REFERENCES Admission(Admission_ID)
);

CREATE TABLE Prescription (
    Prescription_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Doctor_ID INT NOT NULL,
    Date_Issued DATE NOT NULL,
    General_Instructions VARCHAR(300),
    Follow_up_Required BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Medicine (
    Medicine_ID INT PRIMARY KEY,
    Medicine_Name VARCHAR(120) NOT NULL,
    Manufacturer VARCHAR(120) NOT NULL,
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price >= 0),
    Available_Stock INT NOT NULL DEFAULT 0 CHECK (Available_Stock >= 0),
    Expiry_Date DATE NOT NULL,
    UNIQUE (Medicine_Name, Manufacturer)
);

CREATE TABLE Prescription_Medicine (
    Prescription_ID INT NOT NULL,
    Medicine_ID INT NOT NULL,
    Dosage VARCHAR(80) NOT NULL,
    Frequency_Per_Day TINYINT NOT NULL CHECK (Frequency_Per_Day > 0),
    Duration_in_Days SMALLINT NOT NULL CHECK (Duration_in_Days > 0),
    Quantity_Prescribed INT NOT NULL CHECK (Quantity_Prescribed > 0),
    PRIMARY KEY (Prescription_ID, Medicine_ID),
    FOREIGN KEY (Prescription_ID) REFERENCES Prescription(Prescription_ID),
    FOREIGN KEY (Medicine_ID) REFERENCES Medicine(Medicine_ID)
);

CREATE TABLE LabTest (
    Test_ID INT PRIMARY KEY,
    Test_Name VARCHAR(120) NOT NULL UNIQUE,
    Test_Category VARCHAR(30) NOT NULL,
    Test_Cost DECIMAL(10,2) NOT NULL CHECK (Test_Cost > 0),
    Normal_Range VARCHAR(100)
);

CREATE TABLE Patient_LabTest (
    Patient_ID INT NOT NULL,
    Test_ID INT NOT NULL,
    Test_Date DATETIME NOT NULL,
    Result_Value VARCHAR(120),
    Result_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    Ordered_By_Doctor_ID INT NOT NULL,
    Technician_Name VARCHAR(120),
    PRIMARY KEY (Patient_ID, Test_ID, Test_Date),
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID),
    FOREIGN KEY (Test_ID) REFERENCES LabTest(Test_ID),
    FOREIGN KEY (Ordered_By_Doctor_ID) REFERENCES Doctor(Doctor_ID)
);

CREATE TABLE Bill (
    Bill_ID INT PRIMARY KEY,
    Patient_ID INT NOT NULL,
    Bill_Date DATE NOT NULL,
    Consultation_Charges DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Consultation_Charges >= 0),
    Room_Charges DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Room_Charges >= 0),
    Medicine_Charges DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Medicine_Charges >= 0),
    Test_Charges DECIMAL(10,2) NOT NULL DEFAULT 0 CHECK (Test_Charges >= 0),
    Bill_Status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (Patient_ID) REFERENCES Patient(Patient_ID)
);

CREATE TABLE Payment (
    Payment_ID INT PRIMARY KEY,
    Bill_ID INT NOT NULL,
    Payment_Date DATETIME NOT NULL,
    Amount_Paid DECIMAL(10,2) NOT NULL CHECK (Amount_Paid > 0),
    Payment_Mode VARCHAR(20) NOT NULL,
    Transaction_Reference_Number VARCHAR(100) UNIQUE,
    FOREIGN KEY (Bill_ID) REFERENCES Bill(Bill_ID)
);

-- 3. SAMPLE DATA (original Phase 3 records plus extra records for cursor testing)
INSERT INTO Department VALUES
(10, 'Cardiology', 'Block A - Floor 2', 'Dr. Mehta', '210');

INSERT INTO Doctor VALUES
(101, 10, 'Aarav', 'Sharma', 'Cardiologist', '9876501001', 700.00, '2018-06-01'),
(102, 10, 'Ishita', 'Verma', 'Cardiologist', '9876501002', 500.00, '2020-03-15');

INSERT INTO Doctor_Qualification VALUES
(101, 'MD Cardiology'),
(101, 'DM Cardiology'),
(102, 'MD Cardiology');

INSERT INTO Patient VALUES
(1001, 'Anaya', 'Kaur', '2004-04-12', 'Female', 'B+', 'Street 4', 'Rajpura', '140401', '2026-10-20', NULL),
(1002, 'Kabir', 'Singh', '1998-08-20', 'Male', 'O+', 'Street 6', 'Rajpura', '140401', '2026-10-22', NULL),
(1003, 'Meera', 'Sharma', '2001-02-14', 'Female', 'A+', 'Street 8', 'Rajpura', '140401', '2026-10-25', NULL);

INSERT INTO Patient_Contact VALUES
(1001, '9876502001'),
(1001, '9876502002'),
(1002, '9876502003'),
(1003, '9876502004');

INSERT INTO Ward VALUES
(1, 'General Ward A', 'General', 1, 20, 101);

INSERT INTO Bed VALUES
(1, 'A-01', 'Occupied', 1200.00),
(1, 'A-02', 'Vacant', 1200.00),
(1, 'A-03', 'Vacant', 1200.00);

INSERT INTO Appointment VALUES
(5001, 1001, 101, '2026-11-15', '10:30:00', 'Chest discomfort', 'Scheduled'),
(5002, 1002, 101, '2026-12-10', '11:00:00', 'Routine check-up', 'Scheduled'),
(5003, 1003, 102, '2026-12-10', '12:00:00', 'Fever', 'Scheduled');

INSERT INTO Admission VALUES
(6001, 1001, 101, '2026-11-10', NULL, 'Planned', 'Observation');

INSERT INTO Bed_Allotment
(Ward_ID, Bed_Number, Admission_ID, Allotment_Date, Vacated_Date)
VALUES
(1, 'A-01', 6001, '2026-11-10 09:00:00', NULL);

INSERT INTO Prescription VALUES
(7001, 1001, 101, '2026-11-13', 'After meals', TRUE);

INSERT INTO Medicine VALUES
(8001, 'Paracetamol 500 mg', 'HealthCare Labs', 12.50, 250, '2027-12-31');

INSERT INTO Prescription_Medicine VALUES
(7001, 8001, '500 mg', 2, 3, 6);

INSERT INTO LabTest VALUES
(9001, 'Complete Blood Count', 'Pathology', 450.00, 'Reference range'),
(9002, 'Blood Sugar', 'Pathology', 250.00, 'As per lab reference');

INSERT INTO Patient_LabTest VALUES
(1001, 9001, '2026-11-13 11:00:00', 'Awaiting report', 'Pending', 101, 'R. Kumar'),
(1002, 9002, '2026-12-08 10:00:00', NULL, 'Pending', 101, 'S. Kumar'),
(1003, 9001, '2026-12-08 11:00:00', NULL, 'Pending', 102, 'R. Kumar');

INSERT INTO Bill VALUES
(11001, 1001, '2026-11-13', 700.00, 0.00, 75.00, 450.00, 'Partially Paid');

INSERT INTO Payment VALUES
(12001, 11001, '2026-11-13 13:00:00', 500.00, 'UPI', 'HOSP-UPI-0001');

-- 4. VERIFY DATABASE AND SAMPLE DATA
SHOW TABLES;

SELECT * FROM Patient;
SELECT * FROM Doctor;
SELECT * FROM Appointment;
SELECT * FROM Patient_LabTest;
SELECT * FROM Bill;
SELECT * FROM Payment;

USE hospital_phase3;

SHOW TABLES;

SELECT * FROM Bed_Allotment;

SELECT * FROM Patient;

SELECT * FROM Appointment;
DESCRIBE Bill;
DESCRIBE Payment;
SELECT Patient_ID, First_Name, Last_Name
FROM Patient;
USE hospital_phase3;

INSERT INTO Bill
(Bill_ID, Patient_ID, Bill_Date,
 Consultation_Charges, Room_Charges,
 Medicine_Charges, Test_Charges, Bill_Status)
VALUES
(11002, 1001, '2026-12-09',
 1000.00, 2000.00, 500.00, 500.00, 'Pending');
 
 INSERT INTO Payment
(Payment_ID, Bill_ID, Payment_Date, Amount_Paid,
 Payment_Mode, Transaction_Reference_Number)
VALUES
(12002, 11002, NOW(), 2000.00,
 'UPI', 'UPI-HOSP-12002');
 
 SELECT * FROM Bill WHERE Bill_ID = 11002;

SELECT * FROM Payment WHERE Payment_ID = 12002;
SELECT * FROM Bill WHERE Bill_ID = 11002;
SELECT * FROM Appointment;

DELIMITER //

CREATE PROCEDURE DisplayAppointments()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_appointment_id INT;
    DECLARE v_patient_name VARCHAR(100);
    DECLARE v_doctor_name VARCHAR(100);
    DECLARE v_date DATE;
    DECLARE v_time TIME;
    DECLARE v_status VARCHAR(30);

    DECLARE appointment_cursor CURSOR FOR
        SELECT
            a.Appointment_ID,
            CONCAT(p.First_Name, ' ', p.Last_Name),
            CONCAT(d.First_Name, ' ', d.Last_Name),
            a.Appointment_Date,
            a.Appointment_Time,
            a.Status
        FROM Appointment a
        JOIN Patient p ON a.Patient_ID = p.Patient_ID
        JOIN Doctor d ON a.Doctor_ID = d.Doctor_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN appointment_cursor;

    appointment_loop: LOOP

        FETCH appointment_cursor INTO
            v_appointment_id,
            v_patient_name,
            v_doctor_name,
            v_date,
            v_time,
            v_status;

        IF v_done = 1 THEN
            LEAVE appointment_loop;
        END IF;

        SELECT
            v_appointment_id AS Appointment_ID,
            v_patient_name AS Patient_Name,
            v_doctor_name AS Doctor_Name,
            v_date AS Appointment_Date,
            v_time AS Appointment_Time,
            v_status AS Status;

    END LOOP;

    CLOSE appointment_cursor;
END //

DELIMITER ;

CALL DisplayAppointments();
SELECT * FROM Patient_LabTest;
SELECT COUNT(*) FROM Patient_LabTest;
SELECT * FROM LabTest;
DESCRIBE LabTest;
DESCRIBE Patient_LabTest;

USE hospital_phase3;

INSERT INTO LabTest
(Test_ID, Test_Name, Test_Category, Test_Cost, Normal_Range)
VALUES
(201, 'Blood Test', 'Blood', 500.00, 'Normal CBC range'),
(202, 'Thyroid Test', 'Hormone', 800.00, 'TSH: 0.4-4.0'),
(203, 'Blood Sugar', 'Biochemistry', 300.00, '70-100 mg/dL');

INSERT INTO Patient_LabTest
(Patient_ID, Test_ID, Test_Date, Result_Value,
 Result_Status, Ordered_By_Doctor_ID, Technician_Name)
VALUES
(1001, 201, NOW(), NULL, 'Pending', 101, 'Rahul'),
(1002, 202, NOW(), NULL, 'Pending', 101, 'Priya'),
(1003, 203, NOW(), NULL, 'Completed', 102, 'Aman');

SELECT * FROM LabTest;

SELECT * FROM Patient_LabTest;

USE hospital_phase3;

DELIMITER //

CREATE PROCEDURE DisplayPendingLabTests()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_patient_name VARCHAR(100);
    DECLARE v_test_name VARCHAR(120);
    DECLARE v_test_date DATETIME;
    DECLARE v_technician VARCHAR(120);

    DECLARE lab_cursor CURSOR FOR
        SELECT
            CONCAT(p.First_Name, ' ', p.Last_Name),
            l.Test_Name,
            plt.Test_Date,
            plt.Technician_Name
        FROM Patient_LabTest plt
        JOIN Patient p
            ON plt.Patient_ID = p.Patient_ID
        JOIN LabTest l
            ON plt.Test_ID = l.Test_ID
        WHERE plt.Result_Status = 'Pending';

    DECLARE CONTINUE HANDLER FOR NOT FOUND
        SET v_done = 1;

    OPEN lab_cursor;

    lab_loop: LOOP

        FETCH lab_cursor INTO
            v_patient_name,
            v_test_name,
            v_test_date,
            v_technician;

        IF v_done = 1 THEN
            LEAVE lab_loop;
        END IF;

        SELECT
            v_patient_name AS Patient_Name,
            v_test_name AS Test_Name,
            v_test_date AS Test_Date,
            v_technician AS Technician_Name;

    END LOOP;

    CLOSE lab_cursor;
END //

DELIMITER ;
CALL DisplayPendingLabTests();
SELECT Patient_ID, Test_ID, Result_Status
FROM Patient_LabTest;
CALL DisplayPendingLabTests();
DESCRIBE Appointment;

USE hospital_phase3;

DELIMITER //

CREATE PROCEDURE RegisterAppointment(
    IN p_appointment_id INT,
    IN p_patient_id INT,
    IN p_doctor_id INT,
    IN p_date DATE,
    IN p_time TIME,
    IN p_reason VARCHAR(250)
)
BEGIN
    DECLARE v_patient_count INT DEFAULT 0;
    DECLARE v_doctor_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Appointment could not be registered.'
        AS Message;
    END;

    SELECT COUNT(*) INTO v_patient_count
    FROM Patient
    WHERE Patient_ID = p_patient_id;

    SELECT COUNT(*) INTO v_doctor_count
    FROM Doctor
    WHERE Doctor_ID = p_doctor_id;

    IF v_patient_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Patient does not exist';

    ELSEIF v_doctor_count = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Doctor does not exist';

    ELSE
        INSERT INTO Appointment
        (Appointment_ID, Patient_ID, Doctor_ID,
         Appointment_Date, Appointment_Time,
         Reason_for_Visit, Status)
        VALUES
        (p_appointment_id, p_patient_id, p_doctor_id,
         p_date, p_time, p_reason, 'Scheduled');

        SELECT 'Appointment registered successfully.'
        AS Message;
    END IF;
END //

DELIMITER ;

CALL RegisterAppointment(
    5004,
    1001,
    101,
    '2026-12-15',
    '10:00:00',
    'General check-up'
);
SELECT * FROM Appointment
WHERE Appointment_ID = 5004;
SELECT * FROM Bill;
SELECT * FROM Payment;

USE hospital_phase3;

DELIMITER //

CREATE PROCEDURE RecordPayment(
    IN p_payment_id INT,
    IN p_bill_id INT,
    IN p_amount DECIMAL(10,2),
    IN p_mode VARCHAR(20),
    IN p_reference VARCHAR(100)
)
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);
    DECLARE v_exists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        SELECT 'Error: Payment could not be recorded.'
        AS Message;
    END;

    SELECT COUNT(*) INTO v_exists
    FROM Bill
    WHERE Bill_ID = p_bill_id;

    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bill does not exist';

    ELSEIF p_amount <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment must be greater than zero';

    ELSE
        SELECT
            Consultation_Charges + Room_Charges
            + Medicine_Charges + Test_Charges
        INTO v_total
        FROM Bill
        WHERE Bill_ID = p_bill_id;

        SELECT COALESCE(SUM(Amount_Paid), 0)
        INTO v_paid
        FROM Payment
        WHERE Bill_ID = p_bill_id;

        IF p_amount > (v_total - v_paid) THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Payment exceeds remaining balance';
        ELSE
            INSERT INTO Payment
            (Payment_ID, Bill_ID, Payment_Date,
             Amount_Paid, Payment_Mode,
             Transaction_Reference_Number)
            VALUES
            (p_payment_id, p_bill_id, NOW(),
             p_amount, p_mode, p_reference);

            SELECT 'Payment recorded successfully.'
            AS Message;
        END IF;
    END IF;
END //

DELIMITER ;
CALL RecordPayment(
    12003,
    11002,
    1000.00,
    'UPI',
    'UPI-HOSP-12003'
);
SELECT * FROM Payment
WHERE Payment_ID = 12003;

USE hospital_phase3;

DELIMITER //

CREATE FUNCTION CalculateBillTotal(p_bill_id INT)
RETURNS DECIMAL(10,2)
DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);

    SELECT
        Consultation_Charges
        + Room_Charges
        + Medicine_Charges
        + Test_Charges
    INTO v_total
    FROM Bill
    WHERE Bill_ID = p_bill_id;

    RETURN IFNULL(v_total, 0);
END //

DELIMITER ;
SELECT CalculateBillTotal(11002) AS Total_Bill;
DESCRIBE Admission;
USE hospital_phase3;

DELIMITER //

CREATE FUNCTION CalculateStayDays(p_admission_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_days INT;

    SELECT DATEDIFF(
        COALESCE(Discharge_Date, CURDATE()),
        Admission_Date
    )
    INTO v_days
    FROM Admission
    WHERE Admission_ID = p_admission_id;

    RETURN IFNULL(v_days, 0);
END //

DELIMITER ;
SELECT CalculateStayDays(1) AS Stay_Days;
SELECT Admission_ID, Patient_ID, Admission_Date, Discharge_Date
FROM Admission;
SELECT CalculateStayDays(6001) AS Stay_Days;
USE hospital_phase3;

DELIMITER //

CREATE TRIGGER ValidatePayment
BEFORE INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);

    IF NEW.Amount_Paid <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment must be greater than zero';
    END IF;

    SELECT
        Consultation_Charges + Room_Charges +
        Medicine_Charges + Test_Charges
    INTO v_total
    FROM Bill
    WHERE Bill_ID = NEW.Bill_ID;

    SELECT COALESCE(SUM(Amount_Paid), 0)
    INTO v_paid
    FROM Payment
    WHERE Bill_ID = NEW.Bill_ID;

    IF NEW.Amount_Paid > (v_total - v_paid) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Payment exceeds remaining balance';
    END IF;
END //

DELIMITER ;
SHOW TRIGGERS;
INSERT INTO Payment
(Payment_ID, Bill_ID, Payment_Date, Amount_Paid, Payment_Mode, Transaction_Reference_Number)
VALUES
(12004, 11002, NOW(), 500.00, 'UPI', 'UPI-HOSP-12004');
SELECT * FROM Payment WHERE Payment_ID = 12004;
INSERT INTO Payment
(Payment_ID, Bill_ID, Payment_Date, Amount_Paid, Payment_Mode, Transaction_Reference_Number)
VALUES
(12005, 11002, NOW(), 700.00, 'UPI', 'UPI-HOSP-12005');
USE hospital_phase3;

DELIMITER //

CREATE TRIGGER UpdateBillStatus
AFTER INSERT ON Payment
FOR EACH ROW
BEGIN
    DECLARE v_total DECIMAL(10,2);
    DECLARE v_paid DECIMAL(10,2);

    SELECT
        Consultation_Charges + Room_Charges +
        Medicine_Charges + Test_Charges
    INTO v_total
    FROM Bill
    WHERE Bill_ID = NEW.Bill_ID;

    SELECT COALESCE(SUM(Amount_Paid), 0)
    INTO v_paid
    FROM Payment
    WHERE Bill_ID = NEW.Bill_ID;

    UPDATE Bill
    SET Bill_Status =
        CASE
            WHEN v_paid >= v_total THEN 'Paid'
            WHEN v_paid > 0 THEN 'Partially Paid'
            ELSE 'Pending'
        END
    WHERE Bill_ID = NEW.Bill_ID;
END //

DELIMITER ;
SHOW TRIGGERS;
SELECT Bill_ID, Bill_Status
FROM Bill
WHERE Bill_ID = 11002;
INSERT INTO Payment
(Payment_ID, Bill_ID, Payment_Date, Amount_Paid, Payment_Mode, Transaction_Reference_Number)
VALUES
(12006, 11002, NOW(), 500.00, 'UPI', 'UPI-HOSP-12006');
SELECT Bill_ID, Bill_Status
FROM Bill
WHERE Bill_ID = 11002;
