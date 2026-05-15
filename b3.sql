	CREATE DATABASE b3_ss13;
USE b3_ss13;

CREATE TABLE medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

CREATE TABLE price_changes_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2) NOT NULL,
    new_price DECIMAL(18,2) NOT NULL,
    change_type VARCHAR(20) NOT NULL,
    difference_amount DECIMAL(18,2) NOT NULL,
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id)
);

INSERT INTO medicines (medicine_id, name, price, stock) VALUES
(1, 'Amoxicillin 500mg', 15000, 100),
(2, 'Panadol Extra', 5000, 50);

DELIMITER //

CREATE TRIGGER trg_price_change
BEFORE UPDATE ON medicines
FOR EACH ROW
BEGIN
    IF NEW.price <= 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trg_log_price_change
AFTER UPDATE ON medicines
FOR EACH ROW
BEGIN
    IF NEW.price > OLD.price THEN
        INSERT INTO price_changes_log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );
    ELSEIF NEW.price < OLD.price THEN
        INSERT INTO price_changes_log (
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES (
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );
    END IF;
END //

DELIMITER ;

UPDATE medicines
SET price = 18000
WHERE medicine_id = 1;

UPDATE medicines
SET price = 12000
WHERE medicine_id = 1;

UPDATE medicines
SET stock = 200
WHERE medicine_id = 1;

UPDATE medicines
SET price = -5000
WHERE medicine_id = 1;

SELECT * FROM price_changes_log;