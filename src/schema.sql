-- 1. Drop the database if it already exists (Reset)
DROP DATABASE IF EXISTS international_racing_championship;

-- 2. Create the database
CREATE DATABASE international_racing_championship;

-- 3. Select the database
USE international_racing_championship;

-- ==========================================
-- LEVEL 0: Independent Tables (No Foreign Keys)
-- ==========================================

-- 1. Team
CREATE TABLE Team (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(255) NOT NULL UNIQUE,
    base_city VARCHAR(100),
    base_country VARCHAR(100),
    base_street VARCHAR(255),
    base_postal_code VARCHAR(20)
);

-- 2. Track
CREATE TABLE Track (
    track_id INT AUTO_INCREMENT PRIMARY KEY,
    track_name VARCHAR(255) NOT NULL,
    location VARCHAR(255),
    length_km DECIMAL(5, 2)
);

-- 3. Sponsor
CREATE TABLE Sponsor (
    sponsor_id INT AUTO_INCREMENT PRIMARY KEY,
    brand_name VARCHAR(255) NOT NULL
);

-- 4. Official
CREATE TABLE Official (
    official_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(255) NOT NULL
);

-- 5. Service_Type (Lookup Table)
CREATE TABLE Service_Type (
    service_type VARCHAR(100) PRIMARY KEY,
    cost DECIMAL(10, 2) NOT NULL
);

-- 6. Position_Points_Mapping (Lookup Table)
CREATE TABLE Position_Points_Mapping (
    final_position INT PRIMARY KEY,
    points_earned INT NOT NULL
);

-- ==========================================
-- LEVEL 1: Tables with Dependencies on Level 0
-- ==========================================

-- 7. Race
CREATE TABLE Race (
    race_id INT AUTO_INCREMENT PRIMARY KEY,
    event_name VARCHAR(255),
    date DATE,
    laps INT,
    track_id INT NOT NULL,
    FOREIGN KEY (track_id) REFERENCES Track(track_id) ON DELETE CASCADE
);

-- 8. Car
-- Note: team_id is NULLable. On Team delete, set NULL (Phase 1 Requirement)
CREATE TABLE Car (
    car_id INT AUTO_INCREMENT PRIMARY KEY,
    registration_number VARCHAR(100) NOT NULL UNIQUE,
    name VARCHAR(255),
    model VARCHAR(100),
    car_type VARCHAR(50), -- Discriminator
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES Team(team_id) ON DELETE SET NULL
);

-- 9. Team_Contact_Number
CREATE TABLE Team_Contact_Number (
    team_id INT,
    contact_number VARCHAR(100),
    PRIMARY KEY (team_id, contact_number),
    FOREIGN KEY (team_id) REFERENCES Team(team_id) ON DELETE CASCADE
);

-- 10. Pit_Crew_Member
CREATE TABLE Pit_Crew_Member (
    team_id INT,
    member_name VARCHAR(255),
    role VARCHAR(100),
    efficiency_rating DECIMAL(3, 2),
    PRIMARY KEY (team_id, member_name),
    FOREIGN KEY (team_id) REFERENCES Team(team_id) ON DELETE CASCADE
);

-- 11. Sponsor_Team (Junction)
CREATE TABLE Sponsor_Team (
    sponsor_id INT,
    team_id INT,
    PRIMARY KEY (sponsor_id, team_id),
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id) ON DELETE CASCADE,
    FOREIGN KEY (team_id) REFERENCES Team(team_id) ON DELETE CASCADE
);

-- 12. Sponsor_Race_Deal (Junction)
CREATE TABLE Sponsor_Race_Deal (
    sponsor_id INT,
    race_id INT,
    cost DECIMAL(12, 2),
    exposure_time INT,
    PRIMARY KEY (sponsor_id, race_id),
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES Race(race_id) ON DELETE CASCADE
);

-- ==========================================
-- LEVEL 2: Tables with Dependencies on Level 1
-- ==========================================

-- 13. Piston_Cup_Racer (Subclass)
CREATE TABLE Piston_Cup_Racer (
    car_id INT PRIMARY KEY,
    engine_displacement DECIMAL(5, 2),
    piston_cup_points INT,
    FOREIGN KEY (car_id) REFERENCES Car(car_id) ON DELETE CASCADE
);

-- 14. Grand_Prix_Racer (Subclass)
CREATE TABLE Grand_Prix_Racer (
    car_id INT PRIMARY KEY,
    aerodynamic_package VARCHAR(100),
    kers_available BOOLEAN,
    FOREIGN KEY (car_id) REFERENCES Car(car_id) ON DELETE CASCADE
);

-- 15. Maintenance_Record (Weak Entity)
CREATE TABLE Maintenance_Record (
    car_id INT,
    service_date DATE,
    service_type VARCHAR(100),
    mechanic_name VARCHAR(255),
    PRIMARY KEY (car_id, service_date, service_type),
    FOREIGN KEY (car_id) REFERENCES Car(car_id) ON DELETE CASCADE,
    FOREIGN KEY (service_type) REFERENCES Service_Type(service_type) ON DELETE RESTRICT
);

-- 16. Car_Sponsor (Junction)
CREATE TABLE Car_Sponsor (
    car_id INT,
    sponsor_id INT,
    PRIMARY KEY (car_id, sponsor_id),
    FOREIGN KEY (car_id) REFERENCES Car(car_id) ON DELETE CASCADE,
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id) ON DELETE CASCADE
);

-- 17. Official_Race (Junction)
CREATE TABLE Official_Race (
    official_id INT,
    race_id INT,
    PRIMARY KEY (official_id, race_id),
    FOREIGN KEY (official_id) REFERENCES Official(official_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES Race(race_id) ON DELETE CASCADE
);

-- 18. Participates_In (Junction)
CREATE TABLE Participates_In (
    car_id INT,
    race_id INT,
    final_position INT,
    PRIMARY KEY (car_id, race_id),
    FOREIGN KEY (car_id) REFERENCES Car(car_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES Race(race_id) ON DELETE CASCADE,
    FOREIGN KEY (final_position) REFERENCES Position_Points_Mapping(final_position) ON DELETE RESTRICT
);

-- 19. Broadcast (N-ary)
CREATE TABLE Broadcast (
    sponsor_id INT,
    race_id INT,
    track_id INT,
    ad_placement VARCHAR(100),
    PRIMARY KEY (sponsor_id, race_id, track_id),
    FOREIGN KEY (sponsor_id) REFERENCES Sponsor(sponsor_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES Race(race_id) ON DELETE CASCADE,
    FOREIGN KEY (track_id) REFERENCES Track(track_id) ON DELETE CASCADE
);

-- 20. Strategy (N-ary)
CREATE TABLE Strategy (
    team_id INT,
    race_id INT,
    track_id INT,
    pit_stop_plan VARCHAR(255),
    target_lap_time DECIMAL(8, 3),
    fuel_load DECIMAL(5, 2),
    PRIMARY KEY (team_id, race_id, track_id),
    FOREIGN KEY (team_id) REFERENCES Team(team_id) ON DELETE CASCADE,
    FOREIGN KEY (race_id) REFERENCES Race(race_id) ON DELETE CASCADE,
    FOREIGN KEY (track_id) REFERENCES Track(track_id) ON DELETE CASCADE
);