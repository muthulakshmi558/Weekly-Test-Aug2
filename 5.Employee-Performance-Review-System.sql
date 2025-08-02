-- Create database
CREATE DATABASE employee_review_system;
USE employee_review_system;

-- Departments table
CREATE TABLE department (
  department_id INT PRIMARY KEY AUTO_INCREMENT,
  department_name VARCHAR(100)
);

-- Employees table
CREATE TABLE employees (
  employee_id INT PRIMARY KEY AUTO_INCREMENT,
  employee_name VARCHAR(100),
  manager_id INT, -- Self reference to employee_id
  department_id INT,
  FOREIGN KEY (manager_id) REFERENCES employees(employee_id),
  FOREIGN KEY (department_id) REFERENCES department(department_id)
);

-- Reviews table
CREATE TABLE reviews (
  review_id INT PRIMARY KEY AUTO_INCREMENT,
  employee_id INT,
  review_date DATE,
  review_score INT, -- 0 to 100
  comments TEXT,
  FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

INSERT INTO department (department_name) VALUES
('Sales'),
('Engineering'),
('HR');

INSERT INTO employees (employee_name, manager_id, department_id) VALUES
('Ravi Kumar', NULL, 1),      -- Manager (Sales)
('Anita Sharma', NULL, 2),    -- Manager (Engineering)
('Vikram Rao', 1, 1),         -- Reports to Ravi
('Divya Iyer', 2, 2),         -- Reports to Anita
('Manoj Patel', 2, 2),        -- Reports to Anita
('Priya Das', NULL, 3);       -- No manager (HR)

INSERT INTO reviews (employee_id, review_date, review_score, comments) VALUES
(1, '2025-07-01', 88, 'Consistent performer'),
(2, '2025-07-03', 92, 'Excellent leadership'),
(3, '2025-07-05', 67, 'Needs improvement in negotiation'),
(3, '2025-07-28', 75, 'Improved since last review'),
(4, '2025-06-15', 81, 'Solid contribution'),
(4, '2025-07-20', 86, 'Very proactive'),
(5, '2025-07-01', 55, 'Learning phase'),
(5, '2025-07-30', 65, 'Better team coordination'),
(6, '2025-07-15', 72, 'Good HR support'),
(6, '2025-07-30', 79, 'Managed employee conflict well');

SELECT 
  e.employee_id,
  e.employee_name AS employee,
  m.employee_name AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id;

SELECT 
  employee_id,
  review_date,
  review_score,
  ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY review_date DESC) AS review_rank
FROM reviews;

SELECT 
  d.department_name,
  AVG(r.review_score) AS average_score
FROM reviews r
JOIN employees e ON r.employee_id = e.employee_id
JOIN department d ON e.department_id = d.department_id
GROUP BY d.department_name;

SELECT 
  e.employee_name,
  r.review_score,
  CASE
    WHEN r.review_score >= 85 THEN 'Excellent'
    WHEN r.review_score >= 70 THEN 'Good'
    WHEN r.review_score >= 50 THEN 'Average'
    ELSE 'Poor'
  END AS rating
FROM reviews r
JOIN employees e ON r.employee_id = e.employee_id;

SELECT 
  r.review_id,
  e.employee_name,
  r.review_date,
  r.review_score
FROM reviews r
JOIN employees e ON r.employee_id = e.employee_id
WHERE r.review_score IS NOT NULL;

SELECT 
  e.employee_id,
  e.employee_name,
  (
    SELECT r2.review_score
    FROM reviews r2
    WHERE r2.employee_id = e.employee_id
    ORDER BY r2.review_date DESC
    LIMIT 1
  ) AS latest_score
FROM employees e;

SELECT 
  e.employee_name,
  d.department_name,
  r.review_score,
  r.review_date
FROM reviews r
JOIN employees e ON r.employee_id = e.employee_id
JOIN department d ON e.department_id = d.department_id
ORDER BY r.review_score DESC, d.department_name ASC;
