-- CS3466 Database Management Systems Laboratory
-- Experiment 4: Query the database tables and explore sub queries and simple join operations.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 4.1 Single-value subquery
-- ============================================================
USE dbms_lab;

SELECT student_id, student_name
FROM Student
WHERE dept_id = (
    SELECT dept_id
    FROM Department
    WHERE dept_name = 'Computer Applications'
);

-- ============================================================
-- 4.2 Subquery with IN and an aggregate function
-- ============================================================
SELECT student_id, student_name
FROM Student
WHERE student_id IN (
    SELECT student_id
    FROM Enrollment
    WHERE marks > (SELECT AVG(marks) FROM Enrollment)
);

-- ============================================================
-- 4.3 Subquery with EXISTS
-- ============================================================
SELECT s.student_id, s.student_name
FROM Student s
WHERE EXISTS (
    SELECT 1
    FROM Enrollment e
    WHERE e.student_id = s.student_id
);

-- ============================================================
-- 4.4 Correlated subquery
-- ============================================================
SELECT e.student_id, e.course_id, e.marks
FROM Enrollment e
WHERE e.marks > (
    SELECT AVG(e2.marks)
    FROM Enrollment e2
    WHERE e2.course_id = e.course_id
);

-- ============================================================
-- 4.5 Simple join of two tables
-- ============================================================
SELECT s.student_id, s.student_name, e.course_id, e.marks
FROM Student s
JOIN Enrollment e ON e.student_id = s.student_id
ORDER BY s.student_id, e.course_id;

-- ============================================================
-- 4.6 Simple join of three tables
-- ============================================================
SELECT s.student_name, c.course_name, e.marks
FROM Student s
JOIN Enrollment e ON e.student_id = s.student_id
JOIN Course c ON c.course_id = e.course_id
ORDER BY s.student_name, c.course_name;
