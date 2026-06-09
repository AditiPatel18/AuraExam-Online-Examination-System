-- Online Examination System Database Schema

CREATE DATABASE IF NOT EXISTS exam_system;
USE exam_system;

-- 1. Users Table (Candidates)
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    enrollment_no VARCHAR(50),
    department VARCHAR(100),
    status VARCHAR(20) DEFAULT 'ACTIVE',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 2. Admins Table
CREATE TABLE IF NOT EXISTS admins (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 3. Exams Table
CREATE TABLE IF NOT EXISTS exams (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    description TEXT,
    subject VARCHAR(100),
    duration_minutes INT NOT NULL,
    total_marks INT DEFAULT 100,
    passing_marks INT DEFAULT 40,
    pass_percentage DOUBLE DEFAULT 40.0,
    instructions TEXT,
    status VARCHAR(20) DEFAULT 'ACTIVE',
    start_time TIMESTAMP NULL,
    end_time TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 4. Questions Table
CREATE TABLE IF NOT EXISTS questions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    exam_id INT NOT NULL,
    question_text TEXT NOT NULL,
    marks INT DEFAULT 1,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 5. Options Table
CREATE TABLE IF NOT EXISTS options (
    id INT AUTO_INCREMENT PRIMARY KEY,
    question_id INT NOT NULL,
    option_text TEXT NOT NULL,
    option_letter CHAR(1) NOT NULL, -- 'A', 'B', 'C', 'D'
    is_correct BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 6. User Exam Attempts Table
CREATE TABLE IF NOT EXISTS user_exam_attempts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    exam_id INT NOT NULL,
    start_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    end_time TIMESTAMP NULL,
    status VARCHAR(20) DEFAULT 'IN_PROGRESS', -- 'IN_PROGRESS', 'SUBMITTED', 'TIMED_OUT'
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (exam_id) REFERENCES exams(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 7. Answers Table (User selections)
CREATE TABLE IF NOT EXISTS answers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id INT NOT NULL,
    question_id INT NOT NULL,
    selected_option_id INT NULL,
    FOREIGN KEY (attempt_id) REFERENCES user_exam_attempts(id) ON DELETE CASCADE,
    FOREIGN KEY (question_id) REFERENCES questions(id) ON DELETE CASCADE,
    FOREIGN KEY (selected_option_id) REFERENCES options(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 8. Results Table
CREATE TABLE IF NOT EXISTS results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id INT UNIQUE NOT NULL,
    total_questions INT NOT NULL,
    correct_answers INT NOT NULL,
    score INT NOT NULL,
    percentage DOUBLE NOT NULL,
    status VARCHAR(10) NOT NULL, -- 'PASS', 'FAIL'
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (attempt_id) REFERENCES user_exam_attempts(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- 9. Activity Logs Table
CREATE TABLE IF NOT EXISTS activity_logs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    admin_id INT NULL,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    entity_id INT NULL,
    details TEXT,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES admins(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed Data

-- Admin Account: username 'admin', email 'admin@exam.com', password 'admin123'
-- BCrypt hash of 'admin123' is '$2a$10$A.WTZsJYfmFyI7buoGxoV.GQZSKOPC0UI1a/Msos0NFds6nnZNVa6'
INSERT INTO admins (username, email, password) 
VALUES ('admin', 'admin@exam.com', '$2a$10$A.WTZsJYfmFyI7buoGxoV.GQZSKOPC0UI1a/Msos0NFds6nnZNVa6')
ON DUPLICATE KEY UPDATE id=id;

-- Default User Account: name 'Test User', email 'user@exam.com', password 'user123'
-- BCrypt hash of 'user123' is '$2a$10$KTCkB9YEXATuWp5PB23mcuLTDwJcjyaiQ69q6CFbeY4fV47EV2SNK'
INSERT INTO users (full_name, email, phone, password_hash, enrollment_no, department)
VALUES ('Test User', 'user@exam.com', '1234567890', '$2a$10$KTCkB9YEXATuWp5PB23mcuLTDwJcjyaiQ69q6CFbeY4fV47EV2SNK', 'ENR001', 'Computer Science')
ON DUPLICATE KEY UPDATE id=id;

-- Default Java Quiz Exam
INSERT INTO exams (id, title, description, subject, duration_minutes, total_marks, passing_marks, pass_percentage, instructions)
VALUES (1, 'Java Programming Fundamentals', 'A comprehensive quiz testing your foundational knowledge of Java, OOPs, Collections, and Exception Handling.', 'Computer Science', 10, 10, 4, 40.0, 'Read questions carefully. Each question carries 2 marks.')
ON DUPLICATE KEY UPDATE id=id;

-- Questions for Exam 1
-- Q1
INSERT INTO questions (id, exam_id, question_text, marks) VALUES (1, 1, 'Which of the following is NOT a Java access modifier?', 2) ON DUPLICATE KEY UPDATE id=id;
INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES 
(1, 'public', 'A', false),
(1, 'private', 'B', false),
(1, 'protected', 'C', false),
(1, 'internal', 'D', true);

-- Q2
INSERT INTO questions (id, exam_id, question_text, marks) VALUES (2, 1, 'What is the default value of a local variable in Java?', 2) ON DUPLICATE KEY UPDATE id=id;
INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES 
(2, '0', 'A', false),
(2, 'null', 'B', false),
(2, 'Depends on the data type', 'C', false),
(2, 'Local variables do not have default values and must be initialized before use', 'D', true);

-- Q3
INSERT INTO questions (id, exam_id, question_text, marks) VALUES (3, 1, 'Which class is the superclass of all classes in Java?', 2) ON DUPLICATE KEY UPDATE id=id;
INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES 
(3, 'Java.lang.System', 'A', false),
(3, 'Java.lang.Class', 'B', false),
(3, 'Java.lang.Object', 'C', true),
(3, 'Java.lang.String', 'D', false);

-- Q4
INSERT INTO questions (id, exam_id, question_text, marks) VALUES (4, 1, 'Which collection type in Java does NOT allow duplicate elements?', 2) ON DUPLICATE KEY UPDATE id=id;
INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES 
(4, 'List', 'A', false),
(4, 'Set', 'B', true),
(4, 'Queue', 'C', false),
(4, 'Map', 'D', false);

-- Q5
INSERT INTO questions (id, exam_id, question_text, marks) VALUES (5, 1, 'Which of the following statements is true about a constructor in Java?', 2) ON DUPLICATE KEY UPDATE id=id;
INSERT INTO options (question_id, option_text, option_letter, is_correct) VALUES 
(5, 'A constructor can have a return type.', 'A', false),
(5, 'A constructor must have the same name as the class.', 'B', true),
(5, 'Constructors are inherited by subclasses.', 'C', false),
(5, 'Every class must have at least one parameterized constructor.', 'D', false);
