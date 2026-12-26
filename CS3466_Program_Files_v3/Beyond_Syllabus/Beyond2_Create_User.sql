-- Run as an administrator
DROP USER IF EXISTS 'lab_app'@'localhost';
CREATE USER 'lab_app'@'localhost' IDENTIFIED BY 'Use-A-Strong-App-Password1';
GRANT SELECT ON dbms_lab.* TO 'lab_app'@'localhost';
GRANT UPDATE ON dbms_lab.Account TO 'lab_app'@'localhost';
SHOW GRANTS FOR 'lab_app'@'localhost';
