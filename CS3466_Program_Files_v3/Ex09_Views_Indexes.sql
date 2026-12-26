-- CS3466 Database Management Systems Laboratory
-- Experiment 9: Create View and index for database tables with a large number of records.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 9.1 Create a view
-- ============================================================
USE dbms_lab;

CREATE OR REPLACE VIEW StudentDepartmentView AS
SELECT s.student_id, s.student_name, s.city, d.dept_name
FROM Student s
JOIN Department d ON s.dept_id = d.dept_id;

SELECT * FROM StudentDepartmentView
ORDER BY student_id;

-- ============================================================
-- 9.2 Create a table with a large number of records
-- ============================================================
DROP TABLE IF EXISTS StudentLarge;
CREATE TABLE StudentLarge (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    city VARCHAR(40),
    dept_id INT,
    marks DECIMAL(5,2)
);

SET SESSION cte_max_recursion_depth = 10000;

INSERT INTO StudentLarge
WITH RECURSIVE seq AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM seq WHERE n < 10000
)
SELECT n,
       CONCAT('Student', n),
       CONCAT('City', LPAD(n MOD 100, 2, '0')),
       10 * (1 + n MOD 3),
       40 + (n * 7) MOD 61
FROM seq;

SELECT COUNT(*) AS total_rows FROM StudentLarge;
ANALYZE TABLE StudentLarge;

-- ============================================================
-- 9.3 Search the large table without an index
-- ============================================================
EXPLAIN
SELECT student_id, student_name
FROM StudentLarge
WHERE city = 'City25';

-- ============================================================
-- 9.4 Create an index and search again
-- ============================================================
CREATE INDEX idx_large_city
ON StudentLarge(city);

EXPLAIN
SELECT student_id, student_name
FROM StudentLarge
WHERE city = 'City25';

-- ============================================================
-- 9.5 Create a composite index
-- ============================================================
CREATE INDEX idx_large_dept_marks
ON StudentLarge(dept_id, marks);

EXPLAIN
SELECT student_id, marks
FROM StudentLarge
WHERE dept_id = 10 AND marks >= 95;

-- ============================================================
-- 9.6 List the indexes of the table
-- ============================================================
SHOW CREATE TABLE StudentLarge;
