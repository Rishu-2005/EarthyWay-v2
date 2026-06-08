-- Idempotent Migration Script for EarthyWay Updates

USE earthyway;

-- 1. Cache table for geocoding results
CREATE TABLE IF NOT EXISTS GeocodeCache (
    place_name VARCHAR(255) PRIMARY KEY,
    latitude DOUBLE NOT NULL,
    longitude DOUBLE NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Helper procedure to add columns safely without error if they already exist
DELIMITER //
CREATE PROCEDURE AddColumnsIfNotExist()
BEGIN
    -- Check if Users.avatar_path exists
    IF NOT EXISTS (SELECT * FROM information_schema.columns WHERE table_schema='earthyway' AND table_name='Users' AND column_name='avatar_path') THEN
        ALTER TABLE Users ADD COLUMN avatar_path VARCHAR(255) DEFAULT NULL;
    END IF;

    -- Check if Rides.source_lat exists
    IF NOT EXISTS (SELECT * FROM information_schema.columns WHERE table_schema='earthyway' AND table_name='Rides' AND column_name='source_lat') THEN
        ALTER TABLE Rides 
            ADD COLUMN source_lat DOUBLE DEFAULT NULL,
            ADD COLUMN source_lng DOUBLE DEFAULT NULL,
            ADD COLUMN dest_lat DOUBLE DEFAULT NULL,
            ADD COLUMN dest_lng DOUBLE DEFAULT NULL,
            ADD COLUMN source_point POINT DEFAULT NULL,
            ADD COLUMN dest_point POINT DEFAULT NULL,
            ADD COLUMN ride_rules TEXT DEFAULT NULL,
            ADD COLUMN distance_km DOUBLE DEFAULT 0.0,
            ADD COLUMN route_polyline TEXT DEFAULT NULL;
    END IF;
END //
DELIMITER ;

-- Call the procedure
CALL AddColumnsIfNotExist();

-- Drop procedure
DROP PROCEDURE AddColumnsIfNotExist;

-- 3. Create Vehicles table
CREATE TABLE IF NOT EXISTS Vehicles (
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

-- Populate default coordinates for Delhi and Jaipur in existing seeded rides
UPDATE Rides SET source_lat = 28.6139, source_lng = 77.2090, source_point = POINT(77.2090, 28.6139),
                 dest_lat = 26.9124, dest_lng = 75.7873, dest_point = POINT(75.7873, 26.9124),
                 distance_km = 270.0, ride_rules = '["No Smoking", "Large Trunk"]'
             WHERE source = 'Delhi' AND destination = 'Jaipur';

UPDATE Rides SET source_lat = 19.0760, source_lng = 72.8777, source_point = POINT(72.8777, 19.0760),
                 dest_lat = 18.5204, dest_lng = 73.8567, dest_point = POINT(73.8567, 18.5204),
                 distance_km = 150.0, ride_rules = '["No Smoking"]'
             WHERE source = 'Mumbai' AND destination = 'Pune';

UPDATE Rides SET source_lat = 12.9716, source_lng = 77.5946, source_point = POINT(77.5946, 12.9716),
                 dest_lat = 13.0827, dest_lng = 80.2707, dest_point = POINT(80.2707, 13.0827),
                 distance_km = 350.0, ride_rules = '["Pets Welcome"]'
             WHERE source = 'Bangalore' AND destination = 'Chennai';

-- For spatial index, point columns must be NOT NULL, but let's default any remaining ones
UPDATE Rides SET source_lat = 28.6139, source_lng = 77.2090, source_point = POINT(77.2090, 28.6139) WHERE source_point IS NULL;
UPDATE Rides SET dest_lat = 26.9124, dest_lng = 75.7873, dest_point = POINT(75.7873, 26.9124) WHERE dest_point IS NULL;

-- Modify POINT columns to be NOT NULL to allow spatial index
ALTER TABLE Rides MODIFY source_point POINT NOT NULL;
ALTER TABLE Rides MODIFY dest_point POINT NOT NULL;

-- Add spatial indexes if not already exist
-- We can add them safely
ALTER TABLE Rides ADD SPATIAL INDEX idx_source_point (source_point);
ALTER TABLE Rides ADD SPATIAL INDEX idx_dest_point (dest_point);

-- Seed default vehicle for Sarah Jenkins (user_id = 1) so she can publish rides
INSERT INTO Vehicles (owner_id, make, model, color, fuel_type, plate, total_seats, trunk_size) 
SELECT 1, 'Tesla', 'Model 3', 'White', 'EV', 'DL-3C-CA-1234', 5, 'LARGE'
FROM DUAL WHERE NOT EXISTS (SELECT 1 FROM Vehicles WHERE owner_id = 1);
