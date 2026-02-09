-- EasySchool Database Initialization Script
-- Creates all required databases for microservices in single PostgreSQL instance

-- Note: PostgreSQL doesn't support IF NOT EXISTS with CREATE DATABASE
-- If database already exists, you'll get an error which can be ignored

-- Create databases
CREATE DATABASE easyschool_auth;
CREATE DATABASE easyschool_school;
CREATE DATABASE easyschool_student;
CREATE DATABASE easyschool_teacher;
CREATE DATABASE easyschool_parent;
CREATE DATABASE easyschool_attendance;
CREATE DATABASE easyschool_exam;
CREATE DATABASE easyschool_fees;
CREATE DATABASE easyschool_communication;
