-- Create database and use it
CREATE DATABASE IF NOT EXISTS subscription_db;
USE subscription_db;

-- Create users table
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    status VARCHAR(50) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create courses table
CREATE TABLE IF NOT EXISTS courses (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(200) NOT NULL,
    description VARCHAR(1000),
    price DECIMAL(10,2) NOT NULL,
    duration_days INT NOT NULL,
    status VARCHAR(50) DEFAULT 'ACTIVE',
    category VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Create subscriptions table
CREATE TABLE IF NOT EXISTS subscriptions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    course_id BIGINT NOT NULL,
    start_date TIMESTAMP NOT NULL,
    end_date TIMESTAMP NOT NULL,
    status VARCHAR(50) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_user_id (user_id),
    INDEX idx_course_id (course_id),
    INDEX idx_status (status),
    INDEX idx_dates (start_date, end_date)
);

-- Set higher timeout values for data insertion
SET SESSION wait_timeout = 3600;
SET SESSION interactive_timeout = 3600;
SET SESSION max_execution_time = 0;

-- Disable foreign key checks and autocommit for faster inserts
SET foreign_key_checks = 0;
SET autocommit = 0;

-- Insert 10,000 users with batch inserts (1000 records per batch)
DELIMITER $$
CREATE PROCEDURE IF NOT EXISTS InsertUsersBatch()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE batch_size INT DEFAULT 1000;
    DECLARE batch_count INT DEFAULT 0;

    WHILE i <= 10000 DO
        START TRANSACTION;

        SET batch_count = 0;
        WHILE batch_count < batch_size AND i <= 10000 DO
            INSERT INTO users (name, email, phone, status)
            VALUES (
                CONCAT('User ', i),
                CONCAT('user', i, '@example.com'),
                CONCAT('+1555', LPAD(FLOOR(RAND() * 10000000), 7, '0')),
                ELT(FLOOR(RAND() * 3) + 1, 'ACTIVE', 'INACTIVE', 'SUSPENDED')
            );

            SET i = i + 1;
            SET batch_count = batch_count + 1;
        END WHILE;

        COMMIT;
    END WHILE;
END$$
DELIMITER ;

-- Insert 10,000 courses with batch inserts (500 records per batch to handle larger text fields)
DELIMITER $$
CREATE PROCEDURE IF NOT EXISTS InsertCoursesBatch()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE batch_size INT DEFAULT 500;
    DECLARE batch_count INT DEFAULT 0;
    DECLARE course_categories TEXT DEFAULT 'Programming,Design,Marketing,Business,Data Science,AI/ML,Cloud Computing,Cybersecurity,Mobile Development,Web Development';
    DECLARE course_types TEXT DEFAULT 'Programming,Design,Marketing,Business,Data Science';

    WHILE i <= 10000 DO
        START TRANSACTION;

        SET batch_count = 0;
        WHILE batch_count < batch_size AND i <= 10000 DO
            INSERT INTO courses (name, description, price, duration_days, status, category)
            VALUES (
                CONCAT('Course ', i, ' - ', SUBSTRING_INDEX(SUBSTRING_INDEX(course_types, ',', FLOOR(RAND() * 5) + 1), ',', -1)),
                CONCAT('This is a comprehensive course covering advanced topics in ', LOWER(SUBSTRING_INDEX(SUBSTRING_INDEX(course_types, ',', FLOOR(RAND() * 5) + 1), ',', -1)), '. Perfect for professionals looking to enhance their skills and advance their career.'),
                ROUND(RAND() * 500 + 50, 2),
                FLOOR(RAND() * 365) + 7,
                ELT(FLOOR(RAND() * 3) + 1, 'ACTIVE', 'INACTIVE', 'ARCHIVED'),
                SUBSTRING_INDEX(SUBSTRING_INDEX(course_categories, ',', FLOOR(RAND() * 10) + 1), ',', -1)
            );

            SET i = i + 1;
            SET batch_count = batch_count + 1;
        END WHILE;

        COMMIT;
    END WHILE;
END$$
DELIMITER ;

-- Execute the procedures
CALL InsertUsersBatch();
CALL InsertCoursesBatch();

-- Re-enable foreign key checks and autocommit
SET foreign_key_checks = 1;
SET autocommit = 1;

-- Drop the procedures after use
DROP PROCEDURE IF EXISTS InsertUsersBatch;
DROP PROCEDURE IF EXISTS InsertCoursesBatch;

-- Optimize tables for performance
OPTIMIZE TABLE users;
OPTIMIZE TABLE courses;
OPTIMIZE TABLE subscriptions;
