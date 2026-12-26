-- CS3466 Database Management Systems Laboratory
-- Experiment 5: Query the database tables and explore natural, equi and outer joins.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 5.1 Equi join
-- ============================================================
USE dbms_lab;

SELECT s.student_id, s.student_name, d.dept_name
FROM Student s, Department d
WHERE s.dept_id = d.dept_id
ORDER BY s.student_id;

-- ============================================================
-- 5.2 Equi join written with INNER JOIN
-- ============================================================
SELECT s.student_id, s.student_name, d.dept_name
FROM Student s
INNER JOIN Department d ON s.dept_id = d.dept_id
ORDER BY s.student_id;

-- ============================================================
-- 5.3 Natural join
-- ============================================================
SELECT student_id, student_name, dept_name
FROM Student
NATURAL JOIN Department
ORDER BY student_id;

-- ============================================================
-- 5.4 Left outer join
-- ============================================================
SELECT d.dept_id, d.dept_name, s.student_name
FROM Department d
LEFT JOIN Student s ON d.dept_id = s.dept_id
ORDER BY d.dept_id, s.student_id;

-- ============================================================
-- 5.5 Right outer join
-- ============================================================
SELECT d.dept_name, s.student_id, s.student_name
FROM Department d
RIGHT JOIN Student s ON d.dept_id = s.dept_id
ORDER BY s.student_id;

-- ============================================================
-- 5.6 Full outer join using UNION
-- ============================================================
SELECT d.dept_id, d.dept_name, s.student_id, s.student_name
FROM Department d
LEFT JOIN Student s ON d.dept_id = s.dept_id
UNION
SELECT d.dept_id, d.dept_name, s.student_id, s.student_name
FROM Department d
RIGHT JOIN Student s ON d.dept_id = s.dept_id
ORDER BY student_id;
