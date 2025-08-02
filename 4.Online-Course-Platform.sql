-- 1. Create Database
CREATE DATABASE IF NOT EXISTS course_platform_db;
USE course_platform_db;

-- 2. Create Tables

-- Students table
CREATE TABLE students (
    student_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    registered_on DATE
);

-- Courses table
CREATE TABLE courses (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(100),
    instructor VARCHAR(100)
);

-- Enrollments table
CREATE TABLE enrollments (
    enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
    student_id INT,
    course_id INT,
    enrolled_on DATE,
    FOREIGN KEY (student_id) REFERENCES students(student_id),
    FOREIGN KEY (course_id) REFERENCES courses(course_id)
);

-- Grades table
CREATE TABLE grades (
    grade_id INT AUTO_INCREMENT PRIMARY KEY,
    enrollment_id INT,
    score DECIMAL(5,2),
    FOREIGN KEY (enrollment_id) REFERENCES enrollments(enrollment_id)
);

-- Students
INSERT INTO students (name, email, registered_on) VALUES
('Arjun Patel', 'arjun.patel@example.com', '2024-05-12'),
('Neha Singh', 'neha.singh@example.com', '2024-06-03'),
('Ravi Kumar', 'ravi.kumar@example.com', '2024-05-20'),
('Meera Joshi', 'meera.joshi@example.com', '2024-07-01'),
('Dev Sharma', 'dev.sharma@example.com', '2024-06-25');

-- Courses
INSERT INTO courses (course_name, instructor) VALUES
('Data Structures', 'Prof. Anand Iyer'),
('Machine Learning', 'Dr. Kavita Rao'),
('Web Development', 'Ms. Rina Shah');

-- Enrollments
INSERT INTO enrollments (student_id, course_id, enrolled_on) VALUES
(1, 1, '2024-06-01'), -- Arjun in Data Structures
(2, 1, '2024-06-03'), -- Neha in Data Structures
(3, 2, '2024-06-05'), -- Ravi in ML
(4, 2, '2024-06-07'), -- Meera in ML
(5, 3, '2024-06-10'), -- Dev in Web Dev
(1, 2, '2024-06-12'), -- Arjun in ML
(2, 3, '2024-06-14'); -- Neha in Web Dev

-- Grades
INSERT INTO grades (enrollment_id, score) VALUES
(1, 88.5),  -- Arjun in DS
(2, 72.0),  -- Neha in DS
(3, 91.2),  -- Ravi in ML
(4, 67.8),  -- Meera in ML
(5, 74.5),  -- Dev in Web Dev
(6, 95.0),  -- Arjun in ML
(7, 80.0);  -- Neha in Web Dev

-- 3. SELECT: Get list of students filtered by course name
SELECT 
    s.student_id,
    s.name,
    c.course_name
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE c.course_name = 'Data Structures';

-- 4. INNER JOIN: Enrolled students with scores
SELECT 
    s.name AS student_name,
    c.course_name,
    g.score
FROM students s
INNER JOIN enrollments e ON s.student_id = e.student_id
INNER JOIN courses c ON e.course_id = c.course_id
INNER JOIN grades g ON e.enrollment_id = g.enrollment_id;

-- 5. CASE: Assign grade categories
SELECT 
    s.name AS student_name,
    c.course_name,
    g.score,
    CASE
        WHEN g.score >= 85 THEN 'A'
        WHEN g.score >= 70 THEN 'B'
        ELSE 'C'
    END AS grade_category
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
JOIN grades g ON e.enrollment_id = g.enrollment_id;

-- 6. AVG(): Average marks per course
SELECT 
    c.course_name,
    ROUND(AVG(g.score), 2) AS avg_score
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN grades g ON e.enrollment_id = g.enrollment_id
GROUP BY c.course_name;

-- 7. GROUP BY + HAVING: Courses with more than 50 students
SELECT 
    c.course_name,
    COUNT(e.enrollment_id) AS student_count
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
GROUP BY c.course_name
HAVING COUNT(e.enrollment_id) > 50;

-- 8. IN: Students enrolled in specific courses
SELECT 
    s.student_id,
    s.name,
    c.course_name
FROM students s
JOIN enrollments e ON s.student_id = e.student_id
JOIN courses c ON e.course_id = c.course_id
WHERE c.course_name IN ('Data Structures', 'Machine Learning');

-- 9. Correlated Subquery: Top student in each course
SELECT 
    c.course_name,
    s.name AS top_student,
    g.score
FROM courses c
JOIN enrollments e ON c.course_id = e.course_id
JOIN students s ON e.student_id = s.student_id
JOIN grades g ON e.enrollment_id = g.enrollment_id
WHERE g.score = (
    SELECT MAX(g2.score)
    FROM enrollments e2
    JOIN grades g2 ON e2.enrollment_id = g2.enrollment_id
    WHERE e2.course_id = c.course_id
);