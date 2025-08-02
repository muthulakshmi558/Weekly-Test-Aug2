-- Create the database
CREATE DATABASE HospitalVisitTracker;
USE HospitalVisitTracker;

-- Table: patients
CREATE TABLE patients (
    patient_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    gender VARCHAR(10),
    dob DATE
);

-- Table: doctors
CREATE TABLE doctors (
    doctor_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100),
    specialization VARCHAR(100)
);

-- Table: departments
CREATE TABLE departments (
    department_id INT PRIMARY KEY AUTO_INCREMENT,
    department_name VARCHAR(100)
);

-- Table: appointments
CREATE TABLE appointments (
    appointment_id INT PRIMARY KEY AUTO_INCREMENT,
    patient_id INT,
    doctor_id INT,
    department_id INT,
    appointment_date DATE,
    is_emergency BOOLEAN,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

INSERT INTO patients (name, gender, dob) VALUES
('Arun Kumar', 'Male', '1985-06-15'),
('Meena Devi', 'Female', '1990-02-20'),
('Rajesh R', 'Male', '1975-10-05'),
('Priya S', 'Female', '2000-12-10');

INSERT INTO doctors (name, specialization) VALUES
('Dr. Suresh', 'Cardiology'),
('Dr. Anita', 'Neurology'),
('Dr. Ramesh', 'Orthopedics');

INSERT INTO departments (department_name) VALUES
('Cardiology'),
('Neurology'),
('Orthopedics');

INSERT INTO appointments (patient_id, doctor_id, department_id, appointment_date, is_emergency) VALUES
(1, 1, 1, '2025-08-01', FALSE),
(2, 2, 2, '2025-08-02', TRUE),
(3, 3, 3, '2025-08-05', FALSE),
(1, 2, 2, '2025-08-10', FALSE),
(4, NULL, 1, '2025-08-15', TRUE);  -- Patient with no assigned doctor

SELECT p.patient_id, p.name AS patient_name, a.appointment_date, d.name AS doctor_name
FROM patients p
LEFT JOIN appointments a ON p.patient_id = a.patient_id
LEFT JOIN doctors d ON a.doctor_id = d.doctor_id;

SELECT p.name, a.appointment_date, d.name AS doctor_name
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
JOIN doctors d ON a.doctor_id = d.doctor_id
WHERE a.appointment_date BETWEEN '2025-08-01' AND '2025-08-31';

SELECT dept.department_name, COUNT(a.appointment_id) AS total_visits
FROM appointments a
JOIN departments dept ON a.department_id = dept.department_id
GROUP BY dept.department_name;

-- Simulated FULL OUTER JOIN
SELECT a.appointment_id, a.appointment_date, d.name AS doctor_name
FROM appointments a
LEFT JOIN doctors d ON a.doctor_id = d.doctor_id

UNION

SELECT a.appointment_id, a.appointment_date, d.name AS doctor_name
FROM appointments a
RIGHT JOIN doctors d ON a.doctor_id = d.doctor_id;

SELECT daily_summary.appointment_date, COUNT(daily_summary.appointment_id) AS total_appointments
FROM (
    SELECT appointment_id, appointment_date
    FROM appointments
) AS daily_summary
GROUP BY daily_summary.appointment_date;

SELECT p.name AS patient_name, a.appointment_date,
  CASE 
    WHEN a.is_emergency = TRUE THEN 'Emergency'
    ELSE 'Routine'
  END AS visit_type
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id;

-- Regular visits
SELECT p.name AS patient_name, a.appointment_date, 'Routine' AS visit_type
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
WHERE a.is_emergency = FALSE

UNION

-- Emergency visits
SELECT p.name AS patient_name, a.appointment_date, 'Emergency' AS visit_type
FROM appointments a
JOIN patients p ON a.patient_id = p.patient_id
WHERE a.is_emergency = TRUE;
