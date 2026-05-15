CREATE DATABASE b4_ss13;
USE b4_ss13;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);

CREATE TABLE employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);

CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES employees(employee_id)
);

INSERT INTO patients VALUES
(1, 'Nguyen Van An'),
(2, 'Tran Thi Binh'),
(3, 'Le Hoang Cuong');

INSERT INTO employees VALUES
(101, 'Dr Hoang Minh'),
(102, 'Dr Lan Anh');

INSERT INTO appointments VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 101, '2026-06-10 09:30:00', 'Cancelled');

DELIMITER //

CREATE TRIGGER trg_check_double_booking_insert
BEFORE INSERT ON appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND status <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_check_double_booking_update
BEFORE UPDATE ON appointments
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT 1
        FROM appointments
        WHERE doctor_id = NEW.doctor_id
        AND appointment_date = NEW.appointment_date
        AND status <> 'Cancelled'
        AND appointment_id <> OLD.appointment_id
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Bac si da co lich hen vao khung gio nay';
    END IF;
END //

DELIMITER ;

INSERT INTO appointments
VALUES (106, 3, 101, '2026-06-10 10:30:00', 'Pending');

INSERT INTO appointments
VALUES (107, 3, 101, '2026-06-10 08:30:00', 'Pending');

INSERT INTO appointments
VALUES (108, 3, 101, '2026-06-10 09:30:00', 'Pending');

UPDATE appointments
SET status = 'Completed'
WHERE appointment_id = 104;