CREATE DATABASE b5_ss13;
USE b5_ss13;

CREATE TABLE patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

CREATE TABLE services (
    service_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL
);

CREATE TABLE wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active',
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

CREATE TABLE service_usages (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_price DECIMAL(18,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES services(service_id)
);

INSERT INTO patients VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

INSERT INTO services VALUES
(1, 'Sieu am o bung', 200000.00),
(2, 'Xet nghiem mau', 150000.00),
(3, 'Chup X-Quang', 250000.00);

INSERT INTO wallets VALUES
(1, 500000.00, 'Active'),
(2, 50000.00, 'Active'),
(3, 1000000.00, 'Inactive');

DELIMITER //

CREATE TRIGGER AutoDeductWallet
BEFORE INSERT ON service_usages
FOR EACH ROW
BEGIN
    DECLARE service_price DECIMAL(18,2);
    DECLARE wallet_balance DECIMAL(18,2);
    DECLARE wallet_status VARCHAR(20);

    SELECT price
    INTO service_price
    FROM services
    WHERE service_id = NEW.service_id;

    SELECT balance, status
    INTO wallet_balance, wallet_status
    FROM wallets
    WHERE patient_id = NEW.patient_id;

    IF wallet_status = 'Inactive' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: Vi tra truoc dang bi khoa';
    END IF;

    IF wallet_balance < service_price THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'That bai: So du vi khong du de thanh toan';
    END IF;

    SET NEW.actual_price = service_price;

    UPDATE wallets
    SET balance = balance - service_price
    WHERE patient_id = NEW.patient_id;
END //

DELIMITER ;

INSERT INTO service_usages (patient_id, service_id)
VALUES (1, 1);

SELECT * FROM wallets WHERE patient_id = 1;

INSERT INTO service_usages (patient_id, service_id)
VALUES (3, 1);

INSERT INTO service_usages (patient_id, service_id)
VALUES (2, 1);