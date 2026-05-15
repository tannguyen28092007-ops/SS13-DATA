CREATE DATABASE products_management;
USE products_management;

CREATE TABLE products(
    pro_id CHAR(5) PRIMARY KEY,
    pro_name VARCHAR(100) NOT NULL,
    pro_price DECIMAL(10,2) NOT NULL,
    pro_stock INT DEFAULT 0
);

CREATE TABLE orders(
    or_id INT PRIMARY KEY AUTO_INCREMENT,
    or_quantity INT,
    or_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    pro_id CHAR(5),
    FOREIGN KEY (pro_id) REFERENCES products(pro_id)
);

CREATE TABLE history_logs(
    logs_id INT PRIMARY KEY AUTO_INCREMENT,
    event_logs VARCHAR(255) NOT NULL,
    descriptions TEXT,
    date_logs DATETIME DEFAULT CURRENT_TIMESTAMP
);

INSERT INTO products VALUES
('p001', 'Ao so mi', 10000, 5),
('p002', 'Ao thun', 17000, 7),
('p003', 'Ao khoac', 15000, 10),
('p004', 'Quan tay', 30000, 8),
('p005', 'Quan short', 20000, 12);

DELIMITER //

CREATE TRIGGER trigger_before_insert_products
BEFORE INSERT ON products
FOR EACH ROW
BEGIN
    SET NEW.pro_name = UPPER(NEW.pro_name);
END //

DELIMITER ;

INSERT INTO products VALUES
('p006', 'Ao ba lo', 20000, 17),
('p007', 'Quan ong loe', 16000, 3);

DELIMITER //

CREATE TRIGGER trigger_before_insert_orders
BEFORE INSERT ON orders
FOR EACH ROW
BEGIN
    DECLARE stock_temp INT DEFAULT 0;

    SET stock_temp = (
        SELECT pro_stock
        FROM products
        WHERE pro_id = NEW.pro_id
    );

    IF NEW.or_quantity > stock_temp THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So luong trong kho khong du!';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trigger_after_insert_orders
AFTER INSERT ON orders
FOR EACH ROW
BEGIN
    UPDATE products
    SET pro_stock = pro_stock - NEW.or_quantity
    WHERE pro_id = NEW.pro_id;
END //

DELIMITER ;

INSERT INTO orders VALUES
(NULL, 2, DEFAULT, 'p007');

INSERT INTO orders VALUES
(NULL, 3, DEFAULT, 'p005');

DELIMITER //

CREATE TRIGGER trigger_before_update_orders
BEFORE UPDATE ON orders
FOR EACH ROW
BEGIN
    DECLARE current_stock INT DEFAULT 0;
    DECLARE total_stock INT DEFAULT 0;

    SET current_stock = (
        SELECT pro_stock
        FROM products
        WHERE pro_id = NEW.pro_id
    );

    SET total_stock = current_stock + OLD.or_quantity;

    IF NEW.or_quantity < OLD.or_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Khong the cap nhat so luong nho hon so luong ban dau!';
    END IF;

    IF NEW.or_quantity > total_stock THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'So luong ton kho khong du!';
    END IF;
END //

DELIMITER ;

DELIMITER //

CREATE TRIGGER trigger_after_update_orders
AFTER UPDATE ON orders
FOR EACH ROW
BEGIN
    UPDATE products
    SET pro_stock = pro_stock + OLD.or_quantity - NEW.or_quantity
    WHERE pro_id = NEW.pro_id;
END //

DELIMITER ;

UPDATE orders
SET or_quantity = 5
WHERE or_id = 2;

DELIMITER //

CREATE TRIGGER trigger_after_delete_orders
AFTER DELETE ON orders
FOR EACH ROW
BEGIN
    INSERT INTO history_logs VALUES
    (
        NULL,
        'DELETE',
        CONCAT(
            'Ma don hang xoa: ',
            OLD.or_id,
            ' Ma san pham xoa: ',
            OLD.pro_id
        ),
        DEFAULT
    );

    UPDATE products
    SET pro_stock = pro_stock + OLD.or_quantity
    WHERE pro_id = OLD.pro_id;
END //

DELIMITER ;

DELETE FROM orders
WHERE or_id = 2;

SELECT * FROM products;
SELECT * FROM orders;
SELECT * FROM history_logs;