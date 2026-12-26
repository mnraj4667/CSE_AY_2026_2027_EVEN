-- CS3466 DBMS Laboratory: Topic 1 beyond the syllabus
-- Run 00_Common_Setup.sql first. For MySQL 8.0.16 or later

-- B1.1 Common table expression (CTE)
USE dbms_lab;

WITH CourseAverage AS (
    SELECT course_id, AVG(marks) AS average_marks
    FROM Enrollment
    GROUP BY course_id
)
SELECT c.course_name, ROUND(a.average_marks,2) AS average_marks
FROM CourseAverage a
JOIN Course c ON c.course_id = a.course_id
WHERE a.average_marks > 75
ORDER BY a.average_marks DESC;
-- B1.2 Recursive CTE: levels in an organization
DROP TABLE IF EXISTS StaffDemo;
CREATE TABLE StaffDemo (
    staff_id INT PRIMARY KEY,
    staff_name VARCHAR(40) NOT NULL,
    manager_id INT
);
INSERT INTO StaffDemo VALUES
(1,'Principal',NULL), (2,'HOD',1), (3,'Professor',2),
(4,'Lab Assistant',3), (5,'Office Manager',1);

WITH RECURSIVE StaffLevel AS (
    SELECT staff_id, staff_name, 1 AS level_no
    FROM StaffDemo
    WHERE manager_id IS NULL
    UNION ALL
    SELECT s.staff_id, s.staff_name, l.level_no + 1
    FROM StaffDemo s
    JOIN StaffLevel l ON s.manager_id = l.staff_id
)
SELECT * FROM StaffLevel ORDER BY level_no, staff_id;
-- B1.3 Ranking functions: ROW_NUMBER, RANK and DENSE_RANK
DROP TABLE IF EXISTS ScoreDemo;
CREATE TABLE ScoreDemo (
    student_name VARCHAR(40) PRIMARY KEY,
    marks INT NOT NULL
);
INSERT INTO ScoreDemo VALUES
('Asha',92), ('Bala',85), ('Charu',85), ('Deepa',78);

SELECT student_name, marks,
       ROW_NUMBER() OVER (ORDER BY marks DESC, student_name) AS row_no,
       RANK()       OVER (ORDER BY marks DESC) AS rank_no,
       DENSE_RANK() OVER (ORDER BY marks DESC) AS dense_rank_no
FROM ScoreDemo
ORDER BY row_no;
-- B1.4 PARTITION BY: rank students within each course
SELECT c.course_name, s.student_name, e.marks,
       RANK() OVER (PARTITION BY e.course_id ORDER BY e.marks DESC) AS course_rank
FROM Enrollment e
JOIN Student s ON s.student_id = e.student_id
JOIN Course c ON c.course_id = e.course_id
ORDER BY c.course_name, course_rank;
-- B1.5 Running total and comparison with the previous row
DROP TABLE IF EXISTS SalesDemo;
CREATE TABLE SalesDemo (
    sale_date DATE PRIMARY KEY,
    amount DECIMAL(10,2) NOT NULL
);
INSERT INTO SalesDemo VALUES
('2026-12-01',1000), ('2026-12-02',1500),
('2026-12-03',1200), ('2026-12-04',1800);

SELECT sale_date, amount,
       SUM(amount) OVER (ORDER BY sale_date) AS running_total,
       amount - LAG(amount) OVER (ORDER BY sale_date) AS change_from_previous
FROM SalesDemo
ORDER BY sale_date;
