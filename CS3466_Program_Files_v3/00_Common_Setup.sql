-- CS3466 Database Management Systems Laboratory
-- Common sample database setup
-- Run this file FIRST. It is safe to run again; existing rows are kept.
-- For MySQL 8.0.16 or later

CREATE DATABASE IF NOT EXISTS dbms_lab;
USE dbms_lab;

CREATE TABLE IF NOT EXISTS Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(60) NOT NULL,
    email VARCHAR(100) UNIQUE,
    age INT CHECK (age >= 17),
    city VARCHAR(40) DEFAULT 'Chennai',
    dept_id INT,
    FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);

CREATE TABLE IF NOT EXISTS Course (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(60) NOT NULL,
    credits INT NOT NULL CHECK (credits BETWEEN 1 AND 6)
);

CREATE TABLE IF NOT EXISTS Enrollment (
    enroll_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    marks DECIMAL(5,2),
    grade CHAR(2),
    FOREIGN KEY (student_id) REFERENCES Student(student_id),
    FOREIGN KEY (course_id) REFERENCES Course(course_id)
);

INSERT IGNORE INTO Department VALUES
(10,'Computer Applications'),
(20,'Information Technology'),
(30,'Cyber Security');

INSERT IGNORE INTO Student VALUES
(101,'Maniraj','maniraj@example.edu',21,'Chennai',10),
(102,'Fathima','fathima@example.edu',22,'Kanchipuram',20),
(103,'Kumar','kumar@example.edu',20,'Chennai',10),
(104,'Shiva','shiva@example.edu',23,'Vellore',30),
(105,'Rajasingh','rajasingh@example.edu',21,'Chennai',20);

INSERT IGNORE INTO Course VALUES
(501,'Database Systems',4),
(502,'Python Programming',3),
(503,'Cyber Security',4);

INSERT IGNORE INTO Enrollment VALUES
(1,101,501,88,'A'),
(2,102,501,72,'B'),
(3,103,501,91,'A'),
(4,104,503,84,'A'),
(5,105,502,67,'B'),
(6,101,502,79,'B');
