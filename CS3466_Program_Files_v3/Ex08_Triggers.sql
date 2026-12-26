-- CS3466 Database Management Systems Laboratory
-- Experiment 8: Write SQL Triggers for insert, delete, and update operations in a database table.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 8.1 Create the Employee and audit tables
-- ============================================================
USE dbms_lab;

CREATE TABLE IF NOT EXISTS Employee (
    emp_id INT PRIMARY KEY,
    emp_name VARCHAR(60) NOT NULL,
    salary DECIMAL(10,2) NOT NULL
);

CREATE TABLE IF NOT EXISTS Employee_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    emp_id INT,
    action_type VARCHAR(10),
    old_salary DECIMAL(10,2),
    new_salary DECIMAL(10,2),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Clear old rows so that the script can be repeated
-- Workbench "safe updates" blocks DELETE without WHERE, so switch it off briefly
SET @old_safe = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Employee;
SET SQL_SAFE_UPDATES = @old_safe;
TRUNCATE TABLE Employee_Audit;

DROP TRIGGER IF EXISTS trg_employee_insert;
DROP TRIGGER IF EXISTS trg_employee_update;
DROP TRIGGER IF EXISTS trg_employee_delete;

SHOW TABLES LIKE 'Employee%';

-- ============================================================
-- 8.2 Trigger for the INSERT operation
-- ============================================================
DELIMITER //
CREATE TRIGGER trg_employee_insert
AFTER INSERT ON Employee
FOR EACH ROW
BEGIN
    INSERT INTO Employee_Audit
    (emp_id, action_type, old_salary, new_salary)
    VALUES (NEW.emp_id, 'INSERT', NULL, NEW.salary);
END //
DELIMITER ;

INSERT INTO Employee VALUES (501,'Priya',40000);

SELECT audit_id, emp_id, action_type, old_salary, new_salary
FROM Employee_Audit
ORDER BY audit_id;

-- ============================================================
-- 8.3 Trigger for the UPDATE operation
-- ============================================================
DELIMITER //
CREATE TRIGGER trg_employee_update
AFTER UPDATE ON Employee
FOR EACH ROW
BEGIN
    INSERT INTO Employee_Audit
    (emp_id, action_type, old_salary, new_salary)
    VALUES (NEW.emp_id, 'UPDATE', OLD.salary, NEW.salary);
END //
DELIMITER ;

UPDATE Employee SET salary = 45000 WHERE emp_id = 501;

SELECT audit_id, emp_id, action_type, old_salary, new_salary
FROM Employee_Audit
ORDER BY audit_id;

-- ============================================================
-- 8.4 Trigger for the DELETE operation
-- ============================================================
DELIMITER //
CREATE TRIGGER trg_employee_delete
AFTER DELETE ON Employee
FOR EACH ROW
BEGIN
    INSERT INTO Employee_Audit
    (emp_id, action_type, old_salary, new_salary)
    VALUES (OLD.emp_id, 'DELETE', OLD.salary, NULL);
END //
DELIMITER ;

DELETE FROM Employee WHERE emp_id = 501;

SELECT audit_id, emp_id, action_type, old_salary, new_salary
FROM Employee_Audit
ORDER BY audit_id;
