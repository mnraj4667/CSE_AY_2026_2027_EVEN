-- CS3466 Database Management Systems Laboratory
-- Experiment 2: Create a set of tables, add foreign key constraints and incorporate referential integrity.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 2.1 Create a set of tables
-- ============================================================
USE dbms_lab;
DROP TABLE IF EXISTS StudentDemo, DeptDemo;

CREATE TABLE DeptDemo (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL
);

CREATE TABLE StudentDemo (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    dept_id INT
);

-- ============================================================
-- 2.2 Add a foreign key constraint
-- ============================================================
ALTER TABLE StudentDemo
ADD CONSTRAINT fk_student_department
    FOREIGN KEY (dept_id)
    REFERENCES DeptDemo(dept_id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT;

SHOW CREATE TABLE StudentDemo;

-- ============================================================
-- 2.3 Insert parent and child rows
-- ============================================================
INSERT INTO DeptDemo VALUES
(10,'Computer Applications'),
(20,'Information Technology');

INSERT INTO StudentDemo VALUES
(201,'Nila',10),
(202,'Ravi',20);

SELECT s.student_id, s.student_name, d.dept_name
FROM StudentDemo s
JOIN DeptDemo d ON s.dept_id = d.dept_id
ORDER BY s.student_id;

-- ============================================================
-- 2.4 Referential integrity: reject an invalid child row
-- ============================================================
-- Rejected statements are commented out. Remove "-- " and run them one at a time.
-- Department 99 does not exist
-- INSERT INTO StudentDemo VALUES (203,'Test',99);

-- ============================================================
-- 2.5 Referential integrity: ON DELETE RESTRICT
-- ============================================================
-- Rejected statements are commented out. Remove "-- " and run them one at a time.
-- Department 10 still has a student
-- DELETE FROM DeptDemo WHERE dept_id = 10;

-- ============================================================
-- 2.6 Referential integrity: ON UPDATE CASCADE
-- ============================================================
UPDATE DeptDemo SET dept_id = 15 WHERE dept_id = 10;
SELECT * FROM StudentDemo;

-- ============================================================
-- 2.7 Referential integrity: ON DELETE CASCADE
-- ============================================================
DROP TABLE IF EXISTS ProjectMemberDemo, ProjectDemo;

CREATE TABLE ProjectDemo (
    project_id INT PRIMARY KEY,
    project_name VARCHAR(50)
);

CREATE TABLE ProjectMemberDemo (
    member_id INT PRIMARY KEY,
    project_id INT,
    member_name VARCHAR(50),
    FOREIGN KEY (project_id) REFERENCES ProjectDemo(project_id)
        ON DELETE CASCADE
);

INSERT INTO ProjectDemo VALUES (1,'DBMS Mini Project');
INSERT INTO ProjectMemberDemo VALUES
(1,1,'Asha'),(2,1,'Karthik');

SELECT * FROM ProjectMemberDemo;
DELETE FROM ProjectDemo WHERE project_id = 1;
SELECT * FROM ProjectMemberDemo;
