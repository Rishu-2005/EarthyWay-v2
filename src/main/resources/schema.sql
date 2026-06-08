-- Drop database if exists and create earthyway
CREATE DATABASE IF NOT EXISTS earthyway;
USE earthyway;

-- Drop tables in order of dependencies
DROP TABLE IF EXISTS Notifications;
DROP TABLE IF EXISTS Ratings;
DROP TABLE IF EXISTS Bookings;
DROP TABLE IF EXISTS Rides;
DROP TABLE IF EXISTS Vehicles;
DROP TABLE IF EXISTS Users;
DROP TABLE IF EXISTS GeocodeCache;

-- Geocoding cache table
CREATE TABLE GeocodeCache (
    place_name VARCHAR(255) PRIMARY KEY,
    latitude DOUBLE NOT NULL,
    longitude DOUBLE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Users Table
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(20) NOT NULL,
    role ENUM('DRIVER', 'PASSENGER', 'ADMIN') NOT NULL,
    avatar_path VARCHAR(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Vehicles Table
CREATE TABLE Vehicles (
    vehicle_id INT AUTO_INCREMENT PRIMARY KEY,
    owner_id INT NOT NULL,
    make VARCHAR(50) NOT NULL,
    model VARCHAR(50) NOT NULL,
    color VARCHAR(30) NOT NULL,
    fuel_type ENUM('EV', 'HYBRID', 'PETROL', 'DIESEL') NOT NULL,
    plate VARCHAR(20) NOT NULL,
    total_seats INT NOT NULL,
    trunk_size ENUM('SMALL', 'MEDIUM', 'LARGE') NOT NULL,
    FOREIGN KEY (owner_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Rides Table
CREATE TABLE Rides (
    ride_id INT AUTO_INCREMENT PRIMARY KEY,
    driver_id INT NOT NULL,
    source VARCHAR(100) NOT NULL,
    destination VARCHAR(100) NOT NULL,
    ride_date DATETIME NOT NULL,
    seats_available INT NOT NULL,
    fare DECIMAL(10, 2) NOT NULL,
    source_lat DOUBLE NOT NULL,
    source_lng DOUBLE NOT NULL,
    dest_lat DOUBLE NOT NULL,
    dest_lng DOUBLE NOT NULL,
    source_point POINT NOT NULL,
    dest_point POINT NOT NULL,
    ride_rules TEXT DEFAULT NULL,
    distance_km DOUBLE DEFAULT 0.0,
    route_polyline TEXT DEFAULT NULL,
    FOREIGN KEY (driver_id) REFERENCES Users(user_id) ON DELETE CASCADE,
    SPATIAL INDEX idx_source_point (source_point),
    SPATIAL INDEX idx_dest_point (dest_point)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Bookings Table
CREATE TABLE Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    ride_id INT NOT NULL,
    passenger_id INT NOT NULL,
    seats_booked INT NOT NULL,
    status ENUM('CONFIRMED', 'CANCELLED') NOT NULL DEFAULT 'CONFIRMED',
    booked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) ON DELETE CASCADE,
    FOREIGN KEY (passenger_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Ratings Table
CREATE TABLE Ratings (
    rating_id INT AUTO_INCREMENT PRIMARY KEY,
    ride_id INT NOT NULL,
    rater_id INT NOT NULL,
    score INT NOT NULL CHECK (score >= 1 AND score <= 5),
    comment TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ride_id) REFERENCES Rides(ride_id) ON DELETE CASCADE,
    FOREIGN KEY (rater_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Notifications Table (for in-app notifications)
CREATE TABLE Notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    message TEXT NOT NULL,
    is_read BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES Users(user_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Seed Data (Default passwords are 'password123' hashed with BCrypt. Standard BCrypt hash of 'password123' is $2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC)
INSERT INTO Users (name, email, password_hash, phone, role, avatar_path) VALUES 
('Sarah Jenkins', 'sarah@earthyway.com', '$2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC', '+919876543210', 'DRIVER', NULL),
('Marcus Chen', 'marcus@earthyway.com', '$2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC', '+919876543211', 'DRIVER', NULL),
('Rishu Kumar', 'rishu@earthyway.com', '$2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC', '+919876543212', 'PASSENGER', NULL),
('Admin User', 'admin@earthyway.com', '$2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC', '+919876543213', 'ADMIN', NULL),
('New User', 'newuser@earthyway.com', '$2a$10$wWVZ2FHeRofnpqNLtGvzZe5ci4iwvDFokPvBvLHIhBaHxGM6xrIwC', '+919876543214', 'PASSENGER', NULL);

-- Seed Vehicles for drivers
INSERT INTO Vehicles (owner_id, make, model, color, fuel_type, plate, total_seats, trunk_size) VALUES
(1, 'Tesla', 'Model 3', 'White', 'EV', 'DL-3C-CA-1234', 5, 'LARGE'),
(2, 'Hyundai', 'Kona Electric', 'Blue', 'EV', 'KA-51-MD-9999', 5, 'MEDIUM');

-- Seed Rides
INSERT INTO Rides (driver_id, source, destination, ride_date, seats_available, fare, source_lat, source_lng, dest_lat, dest_lng, source_point, dest_point, ride_rules, distance_km, route_polyline) VALUES
(1, 'Delhi', 'Jaipur', DATE_ADD(NOW(), INTERVAL 2 DAY), 4, 450.00, 28.6139, 77.2090, 26.9124, 75.7873, POINT(77.2090, 28.6139), POINT(75.7873, 26.9124), '["No Smoking", "Large Trunk"]', 270.0, NULL),
(1, 'Mumbai', 'Pune', DATE_ADD(NOW(), INTERVAL 3 DAY), 3, 250.00, 19.0760, 72.8777, 18.5204, 73.8567, POINT(72.8777, 19.0760), POINT(73.8567, 18.5204), '["No Smoking"]', 150.0, NULL),
(2, 'Bangalore', 'Chennai', DATE_ADD(NOW(), INTERVAL 1 DAY), 4, 600.00, 12.9716, 77.5946, 13.0827, 80.2707, POINT(77.5946, 12.9716), POINT(80.2707, 13.0827), '["Pets Welcome"]', 350.0, NULL),
(2, 'Delhi', 'Jaipur', DATE_ADD(NOW(), INTERVAL 5 DAY), 2, 400.00, 28.6139, 77.2090, 26.9124, 75.7873, POINT(77.2090, 28.6139), POINT(75.7873, 26.9124), '["No Smoking", "Pets Welcome"]', 270.0, NULL);

-- Seed Bookings
INSERT INTO Bookings (ride_id, passenger_id, seats_booked, status) VALUES
(1, 3, 1, 'CONFIRMED');

-- Update Ride Available seats accordingly
UPDATE Rides SET seats_available = seats_available - 1 WHERE ride_id = 1;

-- Seed Notifications
INSERT INTO Notifications (user_id, message) VALUES
(3, 'Welcome to EarthyWay! Start sharing rides to save emissions.'),
(3, 'Your booking for the ride from Delhi to Jaipur with Sarah Jenkins is confirmed.');
