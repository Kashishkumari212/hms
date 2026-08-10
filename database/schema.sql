-- =====================================================================
-- Hospital Management System - MySQL schema + seed data
-- Run:  mysql -u root -p < database/schema.sql
-- Creates database hms_db with users, doctors, patients, appointments.
-- Safe to re-run: tables are dropped and recreated with seed data.
--
-- Demo logins (passwords are stored SHA-256 hashed by the app):
--   Admin   : admin@hms.com   / admin123
--   Doctor  : doctor@hms.com  / doctor123
--   Doctor2 : priya@hms.com   / doctor123
--   Patient : patient@hms.com / patient123
-- =====================================================================

CREATE DATABASE IF NOT EXISTS hms_db CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE hms_db;

DROP TABLE IF EXISTS appointments;
DROP TABLE IF EXISTS patients;
DROP TABLE IF EXISTS doctors;
DROP TABLE IF EXISTS users;

-- Login accounts for all three roles -----------------------------------
CREATE TABLE users (
    id         INT AUTO_INCREMENT PRIMARY KEY,
    full_name  VARCHAR(100) NOT NULL,
    email      VARCHAR(150) NOT NULL UNIQUE,
    password   VARCHAR(64)  NOT NULL,               -- SHA-256 hex hash
    role       ENUM('ADMIN', 'DOCTOR', 'PATIENT') NOT NULL,
    phone      VARCHAR(20),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Doctor profiles (user_id links to the DOCTOR login, NULL = no login) --
CREATE TABLE doctors (
    id               INT AUTO_INCREMENT PRIMARY KEY,
    user_id          INT UNIQUE,
    name             VARCHAR(100) NOT NULL,
    specialization   VARCHAR(100) NOT NULL,
    qualification    VARCHAR(100),
    experience_years INT DEFAULT 0,
    phone            VARCHAR(20),
    email            VARCHAR(150),
    created_at       TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_doctor_user FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- Patient records (user_id links to the PATIENT login, NULL = walk-in) --
CREATE TABLE patients (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    user_id         INT UNIQUE,
    name            VARCHAR(100) NOT NULL,
    age             INT DEFAULT 0,
    gender          VARCHAR(10),
    blood_group     VARCHAR(5),
    phone           VARCHAR(20),
    address         VARCHAR(255),
    medical_history TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_patient_user FOREIGN KEY (user_id) REFERENCES users(id)
        ON DELETE SET NULL ON UPDATE CASCADE
);

-- Appointments -----------------------------------------------------------
CREATE TABLE appointments (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    patient_id      INT NOT NULL,
    doctor_id       INT NOT NULL,
    appointment_date DATE NOT NULL,
    time_slot       VARCHAR(20) NOT NULL,            -- e.g. '09:00-10:00'
    reason          VARCHAR(255),
    status          ENUM('BOOKED', 'COMPLETED', 'CANCELLED') NOT NULL DEFAULT 'BOOKED',
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_appt_patient FOREIGN KEY (patient_id) REFERENCES patients(id),
    CONSTRAINT fk_appt_doctor  FOREIGN KEY (doctor_id)  REFERENCES doctors(id),
    INDEX idx_appt_doctor_date (doctor_id, appointment_date),
    INDEX idx_appt_patient_date (patient_id, appointment_date)
);

-- Seed users (password column = SHA-256 hash of the demo password) -------
INSERT INTO users (full_name, email, password, role, phone) VALUES
    ('System Admin',    'admin@hms.com',   '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', 'ADMIN',   '9876543210'), -- admin123
    ('Dr. Rahul Mehta', 'doctor@hms.com',  'f348d5628621f3d8f59c8cabda0f8eb0aa7e0514a90be7571020b1336f26c113', 'DOCTOR',  '9812345670'), -- doctor123
    ('Dr. Priya Sharma','priya@hms.com',   'f348d5628621f3d8f59c8cabda0f8eb0aa7e0514a90be7571020b1336f26c113', 'DOCTOR',  '9823456701'), -- doctor123
    ('Amit Kumar',      'patient@hms.com', 'd4587ea9ead060c13fd994f21ecfa7926272a78854a2c20136b10a3c9e53e71e', 'PATIENT', '9934567012'); -- patient123

-- Seed doctors (linked to their logins via SELECT on email) ---------------
INSERT INTO doctors (user_id, name, specialization, qualification, experience_years, phone, email)
SELECT id, 'Dr. Rahul Mehta', 'Cardiology', 'MBBS, MD', 12, '9812345670', 'doctor@hms.com'
FROM users WHERE email = 'doctor@hms.com';

INSERT INTO doctors (user_id, name, specialization, qualification, experience_years, phone, email)
SELECT id, 'Dr. Priya Sharma', 'General Physician', 'MBBS', 8, '9823456701', 'priya@hms.com'
FROM users WHERE email = 'priya@hms.com';

-- Seed patients ------------------------------------------------------------
INSERT INTO patients (user_id, name, age, gender, blood_group, phone, address, medical_history)
SELECT id, 'Amit Kumar', 34, 'Male', 'O+', '9934567012', '12 MG Road, Pune', 'No known allergies. Mild hypertension.'
FROM users WHERE email = 'patient@hms.com';

INSERT INTO patients (name, age, gender, blood_group, phone, address, medical_history) VALUES
    ('Sneha Patil', 28, 'Female', 'A+', '9045678123', '45 FC Road, Pune', 'Asthma - inhaler as needed.');

-- Seed appointments (ids found by email/phone sub-queries) ------------------
INSERT INTO appointments (patient_id, doctor_id, appointment_date, time_slot, reason, status)
SELECT (SELECT id FROM patients WHERE phone = '9934567012'),
       (SELECT id FROM doctors  WHERE email = 'doctor@hms.com'),
       CURDATE() + INTERVAL 1 DAY, '09:00-10:00', 'Chest pain follow-up checkup', 'BOOKED';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, time_slot, reason, status)
SELECT (SELECT id FROM patients WHERE phone = '9045678123'),
       (SELECT id FROM doctors  WHERE email = 'priya@hms.com'),
       CURDATE() + INTERVAL 2 DAY, '10:00-11:00', 'Fever and cold since 3 days', 'BOOKED';

INSERT INTO appointments (patient_id, doctor_id, appointment_date, time_slot, reason, status)
SELECT (SELECT id FROM patients WHERE phone = '9934567012'),
       (SELECT id FROM doctors  WHERE email = 'priya@hms.com'),
       CURDATE() - INTERVAL 1 DAY, '11:00-12:00', 'General health checkup', 'COMPLETED';

-- Quick sanity checks ---------------------------------------------------------
SELECT id, full_name, email, role FROM users;
SELECT (SELECT COUNT(*) FROM doctors)     AS doctors,
       (SELECT COUNT(*) FROM patients)    AS patients,
       (SELECT COUNT(*) FROM appointments) AS appointments;
