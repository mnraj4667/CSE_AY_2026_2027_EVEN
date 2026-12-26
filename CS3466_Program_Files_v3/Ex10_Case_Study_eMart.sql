-- CS3466 Database Management Systems Laboratory
-- Experiment 10: Case Study - Inventory Management for a EMart Grocery Shop
-- Independent file. WARNING: it deletes and recreates the database emart_case.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 10.1 Create the database and tables
-- ============================================================
-- Practice database only: this removes any earlier emart_case
DROP DATABASE IF EXISTS emart_case;
CREATE DATABASE emart_case;
USE emart_case;

CREATE TABLE Supplier (
    supplier_id INT PRIMARY KEY,
    supplier_name VARCHAR(80) NOT NULL,
    phone VARCHAR(15)
);

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(80) NOT NULL,
    category VARCHAR(40),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),
    stock_qty INT NOT NULL CHECK (stock_qty >= 0),
    supplier_id INT NOT NULL,
    FOREIGN KEY (supplier_id) REFERENCES Supplier(supplier_id)
);

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(80) NOT NULL,
    phone VARCHAR(15)
);

CREATE TABLE SalesOrder (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id)
);

CREATE TABLE OrderItem (
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    selling_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES SalesOrder(order_id),
    FOREIGN KEY (product_id) REFERENCES Product(product_id)
);

SHOW TABLES;

-- ============================================================
-- 10.2 Insert the sample records
-- ============================================================
INSERT INTO Supplier VALUES
(1,'Fresh Foods Distributors','9000000001'),
(2,'City Staples Wholesale','9000000002');

INSERT INTO Product VALUES
(101,'Rice 5kg','Grocery',320.00,40,2),
(102,'Sunflower Oil 1L','Grocery',145.00,25,1),
(103,'Bath Soap','Personal Care',45.00,60,1);

INSERT INTO Customer VALUES
(201,'Kavitha','9888800001'),
(202,'Mohan','9888800002');

INSERT INTO SalesOrder VALUES
(301,201,'2026-12-01'),
(302,202,'2026-12-02');

INSERT INTO OrderItem VALUES
(301,101,2,320.00),
(301,103,3,45.00),
(302,102,2,145.00);

SELECT * FROM Product;

-- ============================================================
-- 10.3 Product and supplier listing
-- ============================================================
SELECT p.product_name, p.stock_qty, s.supplier_name
FROM Product p
JOIN Supplier s ON p.supplier_id = s.supplier_id
ORDER BY p.product_id;

-- ============================================================
-- 10.4 Order-wise bill
-- ============================================================
SELECT so.order_id, c.customer_name,
       SUM(oi.quantity * oi.selling_price) AS bill_amount
FROM SalesOrder so
JOIN Customer c ON c.customer_id = so.customer_id
JOIN OrderItem oi ON oi.order_id = so.order_id
GROUP BY so.order_id, c.customer_name
ORDER BY so.order_id;

-- ============================================================
-- 10.5 Low-stock report
-- ============================================================
SELECT product_name, stock_qty
FROM Product
WHERE stock_qty < 30;

-- ============================================================
-- 10.6 View: products with supplier details
-- ============================================================
CREATE VIEW ProductSupplierView AS
SELECT p.product_id, p.product_name, p.unit_price, p.stock_qty,
       s.supplier_name, s.phone AS supplier_phone
FROM Product p
JOIN Supplier s ON p.supplier_id = s.supplier_id;

SELECT product_name, stock_qty, supplier_name
FROM ProductSupplierView
ORDER BY product_id;

-- ============================================================
-- 10.7 Function: total value of an order
-- ============================================================
DELIMITER //
CREATE FUNCTION GetOrderTotal(p_order_id INT)
RETURNS DECIMAL(12,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(12,2);
    SELECT COALESCE(SUM(quantity * selling_price), 0)
    INTO v_total
    FROM OrderItem
    WHERE order_id = p_order_id;
    RETURN v_total;
END //
DELIMITER ;

SELECT GetOrderTotal(301) AS order_total;

-- ============================================================
-- 10.8 Trigger: reduce stock after a sale
-- ============================================================
DELIMITER //
CREATE TRIGGER trg_orderitem_stock
AFTER INSERT ON OrderItem
FOR EACH ROW
BEGIN
    UPDATE Product
    SET stock_qty = stock_qty - NEW.quantity
    WHERE product_id = NEW.product_id;
END //
DELIMITER ;

INSERT INTO SalesOrder VALUES (303,201,'2026-12-03');
INSERT INTO OrderItem VALUES
(303,101,5,320.00),
(303,102,4,145.00);

SELECT GetOrderTotal(303) AS order_total;
SELECT product_name, stock_qty FROM Product ORDER BY product_id;

-- ============================================================
-- 10.9 Trigger: audit of price changes
-- ============================================================
CREATE TABLE Product_Price_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE TRIGGER trg_product_price_audit
AFTER UPDATE ON Product
FOR EACH ROW
BEGIN
    IF OLD.unit_price <> NEW.unit_price THEN
        INSERT INTO Product_Price_Audit
        (product_id, old_price, new_price, changed_by)
        VALUES (NEW.product_id, OLD.unit_price, NEW.unit_price, USER());
    END IF;
END //
DELIMITER ;

UPDATE Product SET unit_price = 335.00 WHERE product_id = 101;
SELECT audit_id, product_id, old_price, new_price, changed_by
FROM Product_Price_Audit;

-- ============================================================
-- 10.10 Validation: reject a sale larger than the stock
-- ============================================================
-- Rejected statements are commented out. Remove "-- " and run them one at a time.
-- INSERT INTO OrderItem VALUES (303,103,500,45.00);
