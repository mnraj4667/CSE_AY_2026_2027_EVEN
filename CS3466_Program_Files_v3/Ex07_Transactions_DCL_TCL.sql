-- CS3466 Database Management Systems Laboratory
-- Experiment 7: Execute complex transactions and realize DCL and TCL commands.
-- Run 00_Common_Setup.sql first. Needs an administrator login (such as root)
-- for CREATE USER, GRANT and REVOKE.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 7.1 Create the Account table
-- ============================================================
USE dbms_lab;

CREATE TABLE IF NOT EXISTS Account (
    account_id INT PRIMARY KEY,
    holder_name VARCHAR(60) NOT NULL,
    balance DECIMAL(12,2) NOT NULL CHECK (balance >= 0)
);

-- Workbench "safe updates" blocks DELETE without WHERE, so switch it off briefly
SET @old_safe = @@SQL_SAFE_UPDATES;
SET SQL_SAFE_UPDATES = 0;
DELETE FROM Account;
SET SQL_SAFE_UPDATES = @old_safe;
INSERT INTO Account VALUES
(1001,'Ramesh',10000.00),
(1002,'Suresh',5000.00);

SELECT * FROM Account ORDER BY account_id;

-- ============================================================
-- 7.2 TCL: transaction with COMMIT
-- ============================================================
START TRANSACTION;
UPDATE Account SET balance = balance - 500 WHERE account_id = 1001;
UPDATE Account SET balance = balance + 500 WHERE account_id = 1002;

-- Verify both balances before making the change permanent
SELECT * FROM Account ORDER BY account_id;
COMMIT;

SELECT * FROM Account ORDER BY account_id;

-- ============================================================
-- 7.3 TCL: transaction with ROLLBACK
-- ============================================================
START TRANSACTION;
UPDATE Account SET balance = balance - 1000 WHERE account_id = 1001;
UPDATE Account SET balance = balance + 1000 WHERE account_id = 1002;
ROLLBACK;

SELECT * FROM Account ORDER BY account_id;

-- ============================================================
-- 7.4 TCL: SAVEPOINT and ROLLBACK TO SAVEPOINT
-- ============================================================
START TRANSACTION;
UPDATE Account SET balance = balance - 200 WHERE account_id = 1001;
SAVEPOINT after_debit;
UPDATE Account SET balance = balance + 200 WHERE account_id = 1002;
ROLLBACK TO SAVEPOINT after_debit;

-- Inside the transaction: the debit is still pending, the credit is undone
SELECT * FROM Account ORDER BY account_id;

-- Cancel the remaining debit as well
ROLLBACK;
SELECT * FROM Account ORDER BY account_id;

-- ============================================================
-- 7.5 DCL: create a user and GRANT a privilege
-- ============================================================
DROP USER IF EXISTS 'lab_reader'@'localhost';
CREATE USER 'lab_reader'@'localhost' IDENTIFIED BY 'Use-A-Strong-Lab-Password1';
GRANT SELECT ON dbms_lab.Student TO 'lab_reader'@'localhost';
SHOW GRANTS FOR 'lab_reader'@'localhost';

-- ============================================================
-- 7.6 DCL: check the granted privilege
-- ============================================================
-- Rejected statements are commented out. Remove "-- " and run them one at a time.
-- In a second terminal: mysql -u lab_reader -p dbms_lab
-- SELECT CURRENT_USER();
-- SELECT student_id, student_name FROM Student;
-- DELETE FROM Student WHERE student_id = 101;

-- ============================================================
-- 7.7 DCL: REVOKE the privilege
-- ============================================================
-- To try the lab_reader login, run the file only up to this point first.
REVOKE SELECT ON dbms_lab.Student FROM 'lab_reader'@'localhost';
SHOW GRANTS FOR 'lab_reader'@'localhost';
