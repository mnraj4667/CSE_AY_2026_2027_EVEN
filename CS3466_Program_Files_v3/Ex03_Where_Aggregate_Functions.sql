-- CS3466 Database Management Systems Laboratory
-- Experiment 3: Query the database tables using different 'where' clause conditions and also implement aggregate functions.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 3.1 WHERE with comparison and logical operators
-- ============================================================
USE dbms_lab;

SELECT student_id, student_name, age, city
FROM Student
WHERE age >= 21 AND city = 'Chennai';

-- ============================================================
-- 3.2 WHERE with BETWEEN and IN
-- ============================================================
SELECT student_id, student_name
FROM Student
WHERE age BETWEEN 20 AND 22
  AND dept_id IN (10,20)
ORDER BY student_id;

-- ============================================================
-- 3.3 WHERE with LIKE
-- ============================================================
SELECT student_name
FROM Student
WHERE student_name LIKE 'M%';

-- ============================================================
-- 3.4 WHERE with IS NULL and IS NOT NULL
-- ============================================================
SELECT enroll_id, student_id FROM Enrollment WHERE grade IS NULL;

SELECT enroll_id, student_id, grade
FROM Enrollment
WHERE grade IS NOT NULL;

-- ============================================================
-- 3.5 Aggregate functions
-- ============================================================
SELECT
    COUNT(*) AS total_enrollments,
    ROUND(AVG(marks),2) AS average_marks,
    MAX(marks) AS highest_marks,
    MIN(marks) AS lowest_marks,
    SUM(marks) AS total_marks
FROM Enrollment;

-- ============================================================
-- 3.6 Aggregate functions with GROUP BY
-- ============================================================
SELECT course_id, COUNT(*) AS students, SUM(marks) AS total_marks
FROM Enrollment
GROUP BY course_id
ORDER BY course_id;

-- ============================================================
-- 3.7 Aggregate functions with HAVING
-- ============================================================
SELECT course_id, COUNT(*) AS students,
       ROUND(AVG(marks),2) AS average_marks
FROM Enrollment
GROUP BY course_id
HAVING COUNT(*) >= 2
ORDER BY average_marks DESC;
