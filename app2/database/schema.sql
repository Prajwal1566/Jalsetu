CREATE DATABASE IF NOT EXISTS jalsetu2 CHARACTER SET utf8mb4;
USE jalsetu2;

CREATE TABLE areas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) NOT NULL UNIQUE,
    phone VARCHAR(15),
    password_hash VARCHAR(100) NOT NULL,
    role ENUM('RESIDENT','ADMIN') NOT NULL DEFAULT 'RESIDENT',
    area_id INT,
    active TINYINT(1) NOT NULL DEFAULT 1,
    reset_requested_at TIMESTAMP NULL DEFAULT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (area_id) REFERENCES areas(id)
);

CREATE TABLE supply_schedules (
    id INT AUTO_INCREMENT PRIMARY KEY,
    area_id INT NOT NULL,
    day_of_week ENUM('MON','TUE','WED','THU','FRI','SAT','SUN') NOT NULL,
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    notes VARCHAR(200),
    FOREIGN KEY (area_id) REFERENCES areas(id)
);

CREATE TABLE complaints (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    area_id INT NOT NULL,
    category ENUM('LEAKAGE','SHORTAGE','QUALITY','NO_SUPPLY','OTHER') NOT NULL,
    description TEXT NOT NULL,
    status ENUM('PENDING','IN_PROGRESS','RESOLVED','REJECTED') NOT NULL DEFAULT 'PENDING',
    admin_remarks VARCHAR(300),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (area_id) REFERENCES areas(id)
);

INSERT INTO areas (name) VALUES ('Ward 1'), ('Ward 2'), ('Ward 3'), ('Ward 4'), ('Ward 5');
