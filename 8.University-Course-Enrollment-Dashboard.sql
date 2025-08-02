-- Create database
CREATE DATABASE UniversityEnrollment;
USE UniversityEnrollment;

-- Table: departments
CREATE TABLE departmentsall (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100)
);

-- Table: students
CREATE TABLE studentsall (
    student_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departmentsall(department_id)
);

-- Table: courses
CREATE TABLE coursesall (
    course_id INT PRIMARY KEY AUTO_INCREMENT,
    course_code VARCHAR(20),
    course_name VARCHAR(100),
    department_id INT,
    FOREIGN KEY (department_id) REFERENCES departmentsall(department_id)
);

-- Table: enrollments
CREATE TABLE enrollmentsall (
    enrollment_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id INT,
    course_id INT,
    grade CHAR(2),
    status ENUM('Enrolled', 'Dropped', 'Completed'),
    FOREIGN KEY (student_id) REFERENCES studentsall(student_id),
    FOREIGN KEY (course_id) REFERENCES coursesall(course_id)
);

INSERT INTO departmentsall (department_name) VALUES
('Computer Science'),
('Mathematics'),
('Physics');

INSERT INTO studentsall (name, department_id) VALUES
('Aarav Kumar', 1),
('Divya R', 1),
('Karan M', 2),
('Sneha V', 3),
('Megha T', 1);

INSERT INTO coursesall (course_code, course_name, department_id) VALUES
('CS101', 'Python Programming', 1),
('CS102', 'SQL Databases', 1),
('MA101', 'Calculus', 2),
('PH101', 'Quantum Mechanics', 3);

INSERT INTO enrollmentsall (student_id, course_id, grade, status) VALUES
(1, 1, 'A', 'Completed'),
(1, 2, 'B', 'Completed'),
(2, 1, 'C', 'Completed'),
(3, 3, 'F', 'Completed'),
(4, 4, 'B', 'Dropped'),
(5, 1, NULL, 'Enrolled');

SELECT c.course_name, COUNT(e.enrollment_id) AS total_enrollments
FROM coursesall c
LEFT JOIN enrollmentsall e ON c.course_id = e.course_id
GROUP BY c.course_id;

SELECT course_name, drop_count
FROM (
    SELECT c.course_name, COUNT(e.enrollment_id) AS drop_count
    FROM coursesall c
    JOIN enrollmentsall e ON c.course_id = e.course_id
    WHERE e.status = 'Dropped'
    GROUP BY c.course_id
) AS drops
WHERE drop_count = (
    SELECT MAX(drop_count)
    FROM (
        SELECT COUNT(enrollment_id) AS drop_count
        FROM enrollmentsall
        WHERE status = 'Dropped'
        GROUP BY course_id
    ) AS drop_stats
);

SELECT s.name
FROM studentsall s
LEFT JOIN enrollmentsall e ON s.student_id = e.student_id
WHERE e.enrollment_id IS NULL;

SELECT s.name, c.course_name, e.grade,
  CASE
    WHEN e.grade IN ('A', 'B', 'C') THEN 'Pass'
    WHEN e.grade = 'F' THEN 'Fail'
    ELSE 'Pending'
  END AS result
FROM enrollmentsall e
JOIN studentsall s ON e.student_id = s.student_id
JOIN coursesall c ON e.course_id = c.course_id;

SELECT course_name, course_code
FROM coursesall
WHERE course_code IN ('CS101', 'CS102');

SELECT s1.name
FROM (
    SELECT s.student_id, s.name
    FROM studentsall s
    JOIN enrollmentsall e ON s.student_id = e.student_id
    JOIN coursesall c ON e.course_id = c.course_id
    WHERE c.course_name = 'Python Programming' AND e.status = 'Completed'
) AS s1
JOIN (
    SELECT s.student_id, s.name
    FROM studentsall s
    JOIN enrollmentsall e ON s.student_id = e.student_id
    JOIN coursesall c ON e.course_id = c.course_id
    WHERE c.course_name = 'SQL Databases' AND e.status = 'Completed'
) AS s2 ON s1.student_id = s2.student_id;
