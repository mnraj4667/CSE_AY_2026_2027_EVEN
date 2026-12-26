-- CS3466 Database Management Systems Laboratory
-- Experiment 1: Create a database table, add constraints (primary key, unique, check, Not null), insert rows, update and delete rows using SQL DDL and DML commands.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 1.1 Create a database table
-- ============================================================
USE dbms_lab;
DROP TABLE IF EXISTS LabEmployee;

CREATE TABLE LabEmployee (
    emp_id INT,
    emp_name VARCHAR(60),
    email VARCHAR(100),
    age INT,
    salary DECIMAL(10,2),
    city VARCHAR(40) DEFAULT 'Chennai'
);

DESCRIBE LabEmployee;

-- ============================================================
-- 1.2 Add a primary key constraint
-- ============================================================
ALTER TABLE LabEmployee
ADD PRIMARY KEY (emp_id);

-- ============================================================
-- 1.3 Add a unique constraint
-- ============================================================
ALTER TABLE LabEmployee
ADD CONSTRAINT uq_emp_email UNIQUE (email);

-- ============================================================
-- 1.4 Add check constraints
-- ============================================================
ALTER TABLE LabEmployee
ADD CONSTRAINT chk_emp_age CHECK (age >= 18),
ADD CONSTRAINT chk_emp_salary CHECK (salary > 0);

-- ============================================================
-- 1.5 Add a not null constraint and verify the table
-- ============================================================
ALTER TABLE LabEmployee
MODIFY emp_name VARCHAR(60) NOT NULL;

SHOW CREATE TABLE LabEmployee;

-- ============================================================
-- 1.6 Insert rows (DML)
-- ============================================================
INSERT INTO LabEmployee
(emp_id, emp_name, email, age, salary)
VALUES
(1, 'Arun', 'arun@example.edu', 25, 35000),
(2, 'Meena', 'meena@example.edu', 28, 42000),
(3, 'Kavin', 'kavin@example.edu', 24, 30000);

SELECT * FROM LabEmployee ORDER BY emp_id;

-- ============================================================
-- 1.7 Verify the constraints with invalid rows
-- ============================================================
-- Rejected statements are commented out. Remove "-- " and run them one at a time.
-- Primary key: emp_id 1 already exists
-- INSERT INTO LabEmployee VALUES (1,'Duplicate','new@example.edu',25,20000,'Chennai');
-- Unique: this email already exists
-- INSERT INTO LabEmployee VALUES (4,'Same Email','arun@example.edu',25,20000,'Chennai');
-- Not null: emp_name is missing
-- INSERT INTO LabEmployee VALUES (4,NULL,'null@example.edu',25,20000,'Chennai');
-- Check: age is below 18
-- INSERT INTO LabEmployee VALUES (5,'Underage','u@example.edu',16,20000,'Chennai');

-- ============================================================
-- 1.8 Update rows (DML)
-- ============================================================
UPDATE LabEmployee
SET salary = 38000
WHERE emp_id = 1;

SELECT emp_id, emp_name, salary
FROM LabEmployee
WHERE emp_id = 1;

-- ============================================================
-- 1.9 Delete rows (DML)
-- ============================================================
DELETE FROM LabEmployee
WHERE emp_id = 3;

SELECT * FROM LabEmployee ORDER BY emp_id;

-- ============================================================
-- 1.10 Alter, truncate and drop a table (DDL)
-- ============================================================
DROP TABLE IF EXISTS LabEmployeeCopy;
CREATE TABLE LabEmployeeCopy LIKE LabEmployee;
INSERT INTO LabEmployeeCopy SELECT * FROM LabEmployee;

ALTER TABLE LabEmployeeCopy ADD COLUMN designation VARCHAR(20);
ALTER TABLE LabEmployeeCopy MODIFY COLUMN designation VARCHAR(40);
DESCRIBE LabEmployeeCopy;

TRUNCATE TABLE LabEmployeeCopy;
SELECT COUNT(*) AS rows_after_truncate FROM LabEmployeeCopy;

DROP TABLE LabEmployeeCopy;
