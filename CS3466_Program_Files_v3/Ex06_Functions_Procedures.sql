-- CS3466 Database Management Systems Laboratory
-- Experiment 6: Write user defined functions and stored procedures in SQL.
-- Run 00_Common_Setup.sql first.
-- For MySQL 8.0.16 or later

-- ============================================================
-- 6.1 Create a user defined function
-- ============================================================
USE dbms_lab;

DROP FUNCTION IF EXISTS GetPerformance;
DELIMITER //

CREATE FUNCTION GetPerformance(p_marks DECIMAL(5,2))
RETURNS VARCHAR(20)
DETERMINISTIC
BEGIN
    DECLARE v_result VARCHAR(20);

    IF p_marks IS NULL OR p_marks < 0 OR p_marks > 100 THEN
        SET v_result = 'Invalid Marks';
    ELSEIF p_marks >= 85 THEN
        SET v_result = 'Excellent';
    ELSEIF p_marks >= 70 THEN
        SET v_result = 'Good';
    ELSEIF p_marks >= 50 THEN
        SET v_result = 'Average';
    ELSE
        SET v_result = 'Needs Support';
    END IF;

    RETURN v_result;
END //

DELIMITER ;

-- ============================================================
-- 6.2 Use the function in a query
-- ============================================================
SELECT student_id, marks, GetPerformance(marks) AS performance
FROM Enrollment
ORDER BY student_id, marks;

-- ============================================================
-- 6.3 Create a stored procedure
-- ============================================================
DROP PROCEDURE IF EXISTS GetDepartmentStudentCount;
DELIMITER //

CREATE PROCEDURE GetDepartmentStudentCount(
    IN p_dept_id INT,
    OUT p_total INT
)
BEGIN
    SELECT COUNT(*)
    INTO p_total
    FROM Student
    WHERE dept_id = p_dept_id;
END //

DELIMITER ;

-- ============================================================
-- 6.4 Call the stored procedure
-- ============================================================
CALL GetDepartmentStudentCount(10, @student_total);
SELECT @student_total AS total_students;
