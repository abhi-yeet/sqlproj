USE international_racing_championship;

-- ==========================================================
-- 1. LOOKUP TABLES (Constants & Configuration)
-- ==========================================================

INSERT INTO Service_Type (service_type, cost) VALUES 
('Tire Change', 1500.00),
('Refuel', 500.00),
('Engine Tuning', 5000.00),
('Bodywork Repair', 12000.00),
('Aerodynamic Adjustment', 2500.00),
('Suspension Calibration', 3000.00),
('Oil Change', 250.00),
('Brake Replacement', 4500.00),
('Electronics Diagnostic', 1200.00),
('Wind Tunnel Test', 15000.00),
('Nitro Boost Install', 8000.00),
('Decal Application', 500.00);

INSERT INTO Position_Points_Mapping (final_position, points_earned) VALUES 
(1, 175), (2, 170), (3, 165), (4, 160), (5, 155), 
(6, 150), (7, 146), (8, 142), (9, 138), (10, 134),
(11, 130), (12, 127), (13, 124), (14, 121), (15, 118),
(16, 115), (17, 112), (18, 109), (19, 106), (20, 103),
(21, 100), (22, 97), (23, 94), (24, 91), (25, 88),
(26, 85), (27, 82), (28, 79), (29, 76), (30, 73);

-- ==========================================================
-- 2. INDEPENDENT ENTITIES (Level 0)
-- ==========================================================

INSERT INTO Sponsor (sponsor_id, brand_name) VALUES 
(1, 'Rust-eze'), (2, 'Dinoco'), (3, 'Hostile Takeover Bank'), (4, 'IGNTR'), 
(5, 'Allinol'), (6, 'Leak Less'), (7, 'Octane Gain'), (8, 'Tow Cap'), 
(9, 'Shiny Wax'), (10, 'Bumper Save'), (11, 'Vitoline'), (12, 'Nitroade'), 
(13, 'Re-Volting'), (14, 'Retread'), (15, 'Spare Mint'), (16, 'Easy Idle'), 
(17, 'Mood Springs'), (18, 'Sputter Stop'), (19, 'Transberry Juice'), (20, 'Combustr'),
(21, 'Gask-its'), (22, 'N2O Cola');

INSERT INTO Track (track_id, track_name, location, length_km) VALUES 
(1, 'Motor Speedway of the South', 'Nashville, TN', 2.4), 
(2, 'Los Angeles International Speedway', 'Los Angeles, CA', 3.0), 
(3, 'Porto Corsa', 'Italy', 5.2), 
(4, 'Tokyo Circuit', 'Japan', 4.8), 
(5, 'Florida International Speedway', 'Florida, USA', 4.0),
(6, 'London Street Circuit', 'London, UK', 5.1),
(7, 'Thomasville Speedway', 'Thomasville, GA', 1.5), 
(8, 'Thunder Hollow Speedway', 'County Road, USA', 0.8),
(9, 'Radiator Springs Grand Prix', 'Radiator Springs, USA', 6.5),
(10, 'Copper Canyon Speedway', 'Arizona, USA', 2.8),
(11, 'Autodromo di Corsa', 'Rome, Italy', 5.8),
(12, 'Neon Pipeline', 'Shanghai, China', 5.4);

INSERT INTO Official (official_id, name) VALUES 
(1, 'Bob Cutlass'), (2, 'Darrell Cartrip'), (3, 'Tex Dinoco'), (4, 'Sheriff'),
(5, 'Brent Mustangburger'), (6, 'David Hobbscap'), (7, 'Natalie Certain'), (8, 'Michael Kachow-Schumacher');

INSERT INTO Team (team_id, team_name, base_city, base_country, base_street, base_postal_code) VALUES 
(1, 'Team Rust-eze', 'Radiator Springs', 'USA', 'Route 66', '85321'),
(2, 'Team Dinoco', 'Houston', 'USA', 'Oil Rig Rd', '77001'),
(3, 'HTB Racing', 'New York', 'USA', 'Wall Street', '10005'),
(4, 'Team IGNTR', 'Los Angeles', 'USA', 'High Tech Blvd', '90001'),
(5, 'Team Grand Prix', 'Rome', 'Italy', 'Via Appia', '00100'),
(6, 'Team Octane Gain', 'Austin', 'USA', 'Speedway Blvd', '73301'),
(7, 'Team Tow Cap', 'Charlotte', 'USA', 'Hitch Road', '28202'),
(8, 'Team Brazil', 'Rio de Janeiro', 'Brazil', 'Carnival St', '20000'),
(9, 'Team America', 'Detroit', 'USA', 'Motor City Dr', '48201'),
(10, 'Team Vitoline', 'Etowah', 'USA', 'Gasket Lane', '37331'),
(11, 'Team Nitroade', 'Aiken', 'USA', 'Energy Dr', '29801'),
(12, 'Team Shiny Wax', 'Waxahachie', 'USA', 'Buff Street', '75165'),
(13, 'Team Leak Less', 'Wichita', 'USA', 'Drip Pan Ln', '67202'),
(14, 'Team Re-Volting', 'Voltage', 'USA', 'Battery Park', '90210'),
(15, 'Team Retread', 'Akron', 'USA', 'Rubber Rd', '44301'),
(16, 'Team Easy Idle', 'Free Spin', 'USA', 'Lazy Lane', '12345'),
(17, 'Team Mood Springs', 'Bouncy', 'USA', 'Coil Court', '67890'),
(18, 'Team Sputter Stop', 'Stalling', 'USA', 'Clutch Ave', '54321'), 
(19, 'Team Gask-its', 'Sealsville', 'USA', 'O-Ring Dr', '11223'), 
(20, 'Team France', 'Paris', 'France', 'Rue Vitesse', '75001'), 
(21, 'Team Germany', 'Stuttgart', 'Germany', 'Autobahn 1', '70173'), 
(22, 'Team Spain', 'Madrid', 'Spain', 'Calle Rapida', '28001');

-- ==========================================================
-- 3. DEPENDENT ENTITIES (Level 1)
-- ==========================================================

INSERT INTO Team_Contact_Number (team_id, contact_number) VALUES 
(1, '555-0095'), (1, '555-KACHOW'), (2, '555-0043'), (2, '555-KING43'),
(3, '555-0086'), (4, '555-2025'), (5, '39-06-1234'), (6, '555-0019'),
(7, '555-0004'), (8, '55-21-9999'), (9, '555-0024'), (10, '555-0061'),
(11, '555-0028'), (12, '555-0082'), (13, '555-0052'), (14, '555-0084'),
(15, '555-0079'), (16, '555-0051'), (17, '555-0033'), (18, '555-0092'),
(19, '555-0080'), (20, '33-1-5555'), (21, '49-711-911'), (22, '34-91-5555');

INSERT INTO Pit_Crew_Member (team_id, member_name, role, efficiency_rating) VALUES 
(1, 'Guido', 'Tire Changer', 9.99), 
(1, 'Luigi', 'Tire Manager', 9.50),
(1, 'Fillmore', 'Fuel Specialist', 7.50),
(1, 'Sarge', 'Strategist', 9.00),
(2, 'Luke Pettlework', 'Crew Chief', 8.80), 
(3, 'Bruiser', 'Tire Changer', 8.00), 
(4, 'Ray Reverham', 'Data Analyst', 9.80),
(5, 'Giuseppe', 'Mechanic', 8.50),
(6, 'Bobby Crew Chief', 'Crew Chief', 8.20),
(10, 'James Cleanair', 'Fuel Specialist', 7.80),
(11, 'Phil Tankson', 'Tire Changer', 7.90),
(13, 'Stacy Leakless', 'Crew Chief', 7.50),
(14, 'Davey Crew', 'Mechanic', 8.10),
(18, 'Spike', 'Tire Changer', 7.20),
(19, 'Gasket Guy', 'Fuel Specialist', 7.60),
(20, 'Bruno', 'Crew Chief', 8.90),
(21, 'Hans', 'Aerodynamicist', 9.20),
(22, 'Carlos', 'Tire Changer', 8.40),
(8, 'Rio Crew', 'Mechanic', 8.00),
(9, 'Detroit Dan', 'Crew Chief', 8.30),
(1, 'Mater', 'Moral Support', 2.00), 
(2, 'Mrs. The King', 'Manager', 9.00),
(4, 'Holo-Chief', 'AI Strategist', 9.90),
(15, 'Rubber Rick', 'Tire Changer', 7.70),
(17, 'Boing', 'Suspension Tech', 6.50);

INSERT INTO Race (race_id, event_name, date, laps, track_id) VALUES 
(1, 'The Dinoco 400', '2025-06-15', 400, 1), 
(2, 'Piston Cup Tie-Breaker', '2025-07-01', 200, 2), 
(3, 'World Grand Prix Tokyo', '2025-08-20', 60, 4), 
(4, 'Florida 500', '2025-09-10', 500, 5),
(5, 'Porto Corsa Grand Prix', '2025-08-27', 75, 3),
(6, 'London Grand Prix', '2025-09-03', 65, 6),
(7, 'Rustbelt 350', '2025-05-10', 350, 8), 
(8, 'Thomasville Tribute', '2025-10-15', 100, 7),
(9, 'Radiator Springs Invitational', '2025-11-01', 50, 9), 
(10, 'Copper Canyon Shootout', '2025-04-20', 150, 10), 
(11, 'Rome Street Race', '2025-08-25', 70, 11), 
(12, 'Neon Night Run', '2025-08-15', 60, 12);

-- 30 Cars (Full Field)
INSERT INTO Car (car_id, registration_number, name, model, car_type, team_id) VALUES 
(1, '95-LIGHT', 'Lightning McQueen', 'Corvette C6.R', 'Piston_Cup_Racer', 1),
(2, '43-KING', 'Strip Weathers', 'Plymouth Superbird', 'Piston_Cup_Racer', 2),
(3, '86-CHICK', 'Chick Hicks', 'Buick Regal', 'Piston_Cup_Racer', 3),
(4, '20-STORM', 'Jackson Storm', 'Next Gen Custom', 'Piston_Cup_Racer', 4),
(5, '01-FRAN', 'Francesco Bernoulli', 'F1 Prototype', 'Grand_Prix_Racer', 5),
(6, '51-CRUZ', 'Cruz Ramirez', '2017 CRS Coupe', 'Piston_Cup_Racer', 2),
(7, '19-BOBBY', 'Bobby Swift', 'Octane Gain Racer', 'Piston_Cup_Racer', 6),
(8, '04-CAL', 'Cal Weathers', 'Capital Motors', 'Piston_Cup_Racer', 7),
(9, '08-CARLA', 'Carla Veloso', 'Le Motor Prototype', 'Grand_Prix_Racer', 8),
(10, '24-JEFF', 'Jeff Gorvette', 'Corvette C7.R', 'Grand_Prix_Racer', 9),
(11, '61-VITO', 'Chase Racelott', 'Next Gen Racer', 'Piston_Cup_Racer', 10),
(12, '28-NITRO', 'Tim Treadless', 'Next Gen Racer', 'Piston_Cup_Racer', 11),
(13, '82-SHINY', 'Darren Leadfoot', 'Stock Car', 'Piston_Cup_Racer', 12),
(14, '02-SHU', 'Shu Todoroki', 'Le Motor Prototype', 'Grand_Prix_Racer', 4),
(15, '09-NIGEL', 'Nigel Gearsley', 'Aston Martin DBR9', 'Grand_Prix_Racer', 5),
(16, '52-CLAUDE', 'Claude Scruggs', 'Stock Car', 'Piston_Cup_Racer', 13),
(17, '84-DAVEY', 'Davey Apex', 'Next Gen Racer', 'Piston_Cup_Racer', 14),
(18, '79-HAUL', 'Haul Inngas', 'Next Gen Racer', 'Piston_Cup_Racer', 15),
(19, '51-RUBY', 'Ruby Easy Oaks', 'Stock Car', 'Piston_Cup_Racer', 16),
(20, '33-DUD', 'Dud Throttleman', 'Stock Car', 'Piston_Cup_Racer', 17),
(21, '92-SPUT', 'Murray Clutchburn', 'Stock Car', 'Piston_Cup_Racer', 18),
(22, '80-GASK', 'Rex Revler', 'Stock Car', 'Piston_Cup_Racer', 19),
(23, '06-RAOUL', 'Raoul CaRoule', 'WRC Rally Car', 'Grand_Prix_Racer', 20),
(24, '04-MAX', 'Max Schnell', 'DTM Racer', 'Grand_Prix_Racer', 21),
(25, '05-MIGUEL', 'Miguel Camino', 'Grand Touring', 'Grand_Prix_Racer', 22),
(26, '11-CHUKI', 'Chuki', 'Japanese Hatchback', 'Grand_Prix_Racer', 4),
(27, '10-RIP', 'Rip Clutchgoneski', 'Open Wheel Racer', 'Grand_Prix_Racer', 5),
(28, '36-TANK', 'Reb Meeker', 'Stock Car', 'Piston_Cup_Racer', 11),
(29, '39-VIEW', 'Michael Rotor', 'Next Gen Racer', 'Piston_Cup_Racer', 4),
(30, '123-NOST', 'Kevin Shiftright', 'Stock Car', 'Piston_Cup_Racer', 18);

-- ==========================================================
-- 4. SUBCLASSES & RELATIONSHIPS (Level 2)
-- ==========================================================

INSERT INTO Piston_Cup_Racer (car_id, engine_displacement, piston_cup_points) VALUES 
(1, 5.8, 5000), (2, 7.0, 5000), (3, 5.5, 4950), (4, 6.0, 6000), 
(6, 5.9, 3200), (7, 5.8, 4100), (8, 5.8, 3900), (11, 5.9, 4500), 
(12, 5.9, 4400), (13, 5.7, 3800), (16, 5.7, 3700), (17, 6.0, 4600), 
(18, 6.0, 4550), (19, 5.7, 3600), (20, 5.7, 3500),
(21, 5.8, 3750), (22, 5.8, 3850), (28, 5.7, 3400), (29, 6.0, 4700), (30, 5.6, 3300);

INSERT INTO Grand_Prix_Racer (car_id, aerodynamic_package, kers_available) VALUES 
(5, 'High Downforce F1', TRUE), (9, 'Le Mans Proto', TRUE), (10, 'GT Endurance', FALSE),
(14, 'LMP2 Standard', TRUE), (15, 'GT High Speed', FALSE), (23, 'Rally Spec', TRUE),
(24, 'DTM Aero', FALSE), (25, 'Super GT', FALSE), (26, 'Tuner Spec', FALSE), (27, 'IndyCar Spec', TRUE);

INSERT INTO Sponsor_Team (sponsor_id, team_id) VALUES 
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (7, 6), (8, 7), (5, 8), 
(5, 9), (11, 10), (12, 11), (9, 12), (6, 13), (13, 14), (14, 15), (16, 16), (17, 17), 
(18, 18), (21, 19), (5, 20), (5, 21), (5, 22);

INSERT INTO Sponsor_Race_Deal (sponsor_id, race_id, cost, exposure_time) VALUES 
(2, 1, 1000000.00, 120), (1, 2, 500000.00, 60), (5, 3, 2000000.00, 180), 
(4, 4, 1500000.00, 150), (5, 5, 1800000.00, 160), (5, 6, 1900000.00, 170), 
(10, 7, 300000.00, 90), (2, 8, 250000.00, 60),
(1, 9, 400000.00, 90), (7, 10, 350000.00, 80), (5, 11, 1500000.00, 140), (4, 12, 1200000.00, 130);

-- ==========================================================
-- 5. COMPLEX RELATIONSHIPS (Level 3)
-- ==========================================================

INSERT INTO Maintenance_Record (car_id, service_date, service_type, mechanic_name) VALUES 
(1, '2025-06-14', 'Tire Change', 'Guido'), (1, '2025-06-14', 'Refuel', 'Fillmore'),
(3, '2025-06-14', 'Engine Tuning', 'Chief Chick'), (4, '2025-09-09', 'Aerodynamic Adjustment', 'Ray'),
(5, '2025-08-19', 'Suspension Calibration', 'Giuseppe'), (6, '2025-09-01', 'Oil Change', 'Tex'),
(7, '2025-05-09', 'Brake Replacement', 'Danny'), (2, '2025-07-02', 'Bodywork Repair', 'Luke'),
(23, '2025-08-24', 'Tire Change', 'Raoul Crew'), (24, '2025-08-24', 'Refuel', 'Max Crew'),
(25, '2025-08-24', 'Engine Tuning', 'Miguel Crew'), (26, '2025-08-14', 'Electronics Diagnostic', 'Chuki Crew'),
(27, '2025-08-14', 'Nitro Boost Install', 'Rip Crew');

INSERT INTO Car_Sponsor (car_id, sponsor_id) VALUES
(1, 1), (2, 2), (3, 3), (4, 4), (5, 5), (6, 2), (7, 7), (8, 8), (9, 5), (10, 5), 
(11, 11), (12, 12), (13, 9), (14, 4), (15, 5), (16, 6), (17, 13), (18, 14), (19, 16), (20, 17),
(21, 18), (22, 21), (23, 5), (24, 5), (25, 5), (26, 4), (27, 5), (28, 12), (29, 4), (30, 18);

INSERT INTO Participates_In (car_id, race_id, final_position) VALUES 
-- Race 1: Dinoco 400
(1, 1, 1), (2, 1, 2), (3, 1, 3), (4, 1, 4), (6, 1, 5), (7, 1, 6), (8, 1, 7), (11, 1, 8), (12, 1, 9), (13, 1, 10),
(16, 1, 11), (17, 1, 12), (18, 1, 13), (19, 1, 14), (20, 1, 15), (21, 1, 16), (22, 1, 17), (28, 1, 18), (29, 1, 19), (30, 1, 20),
-- Race 2: Tie Breaker
(1, 2, 2), (2, 2, 3), (3, 2, 1), (4, 2, 4), (5, 2, 5), (6, 2, 6), (7, 2, 7), (8, 2, 8), (9, 2, 9), (10, 2, 10),
(11, 2, 11), (12, 2, 12), (13, 2, 13), (14, 2, 14), (15, 2, 15), (16, 2, 16), (17, 2, 17), (18, 2, 18), (19, 2, 19), (20, 2, 20),
-- Race 3: Tokyo (WGP)
(5, 3, 1), (1, 3, 2), (9, 3, 3), (14, 3, 4), (15, 3, 5), (23, 3, 6), (24, 3, 7), (25, 3, 8), (26, 3, 9), (27, 3, 10),
(10, 3, 11), (2, 3, 12), (3, 3, 13), (4, 3, 14), (6, 3, 15), (7, 3, 16), (8, 3, 17), (11, 3, 18), (12, 3, 19), (13, 3, 20),
-- Race 4: Florida 500
(4, 4, 1), (6, 4, 2), (11, 4, 3), (12, 4, 4), (17, 4, 5), (18, 4, 6), (29, 4, 7), (1, 4, 8), (7, 4, 9), (8, 4, 10),
(3, 4, 20), (2, 4, 19), (13, 4, 15), (16, 4, 16), (19, 4, 17), (20, 4, 18), (21, 4, 11), (22, 4, 12), (28, 4, 13), (30, 4, 14),
-- Race 5: Porto Corsa
(5, 5, 1), (9, 5, 2), (15, 5, 3), (1, 5, 4), (2, 5, 5), (3, 5, 6), (4, 5, 7), (6, 5, 8), (7, 5, 9), (8, 5, 10),
(10, 5, 11), (11, 5, 12), (12, 5, 13), (13, 5, 14), (14, 5, 15), (16, 5, 16), (17, 5, 17), (18, 5, 18), (19, 5, 19), (20, 5, 20),
-- Race 6: London
(1, 6, 1), (5, 6, 2), (10, 6, 3), (14, 6, 4), (2, 6, 5), (3, 6, 6), (4, 6, 7), (6, 6, 8), (7, 6, 9), (8, 6, 10),
(9, 6, 11), (11, 6, 12), (12, 6, 13), (13, 6, 14), (15, 6, 15), (16, 6, 16), (17, 6, 17), (18, 6, 18), (19, 6, 19), (20, 6, 20),
-- Race 7: Rustbelt
(4, 7, 1), (1, 7, 2), (7, 7, 3), (11, 7, 4), (17, 7, 5), (2, 7, 6), (3, 7, 7), (5, 7, 8), (6, 7, 9), (8, 7, 10),
(9, 7, 11), (10, 7, 12), (12, 7, 13), (13, 7, 14), (14, 7, 15), (15, 7, 16), (16, 7, 17), (18, 7, 18), (19, 7, 19), (20, 7, 20),
-- Race 8: Thomasville
(1, 8, 1), (6, 8, 2), (2, 8, 3), (8, 8, 4), (13, 8, 5), (3, 8, 6), (4, 8, 7), (5, 8, 8), (7, 8, 9), (9, 8, 10),
(10, 8, 11), (11, 8, 12), (12, 8, 13), (14, 8, 14), (15, 8, 15), (16, 8, 16), (17, 8, 17), (18, 8, 18), (19, 8, 19), (20, 8, 20);

INSERT INTO Broadcast (sponsor_id, race_id, track_id, ad_placement) VALUES 
(2, 1, 1, 'Start/Finish Line'), (1, 2, 2, 'Turn 3 Billboard'), (5, 3, 4, 'Pit Board'), (4, 4, 5, 'Jumbotron'),
(9, 7, 8, 'Infield Grass'), (5, 5, 3, 'Bridge Banner'), (5, 6, 6, 'Arch'), (2, 8, 7, 'Bleachers'),
(1, 9, 9, 'Canyon Wall'), (7, 10, 10, 'Cliffside Sign'), (5, 11, 11, 'Colosseum Banner'), (4, 12, 12, 'Neon Sign');

INSERT INTO Strategy (team_id, race_id, track_id, pit_stop_plan, target_lap_time, fuel_load) VALUES 
(1, 1, 1, 'Two-stop conservation', 28.5, 40.00), (3, 1, 1, 'Blocking', 29.0, 35.00), (4, 4, 5, 'Simulator line', 45.2, 55.00),
(5, 3, 4, 'Wet tires, high downforce', 58.5, 60.00), (20, 3, 4, 'Rally drift style', 59.2, 62.00), (21, 3, 4, 'Precision cornering', 58.9, 61.00),
(1, 2, 2, 'Tire saving', 30.5, 45.00), (3, 2, 2, 'Aggressive contact', 30.8, 45.00), (1, 9, 9, 'Off-road suspension', 72.0, 40.00),
(5, 11, 11, 'Cobblestone setup', 65.5, 50.00), (4, 12, 12, 'Sprint mapping', 50.0, 35.00), (8, 6, 6, 'Tight street steering', 62.0, 55.00),
(12, 10, 10, 'High altitude mix', 38.5, 40.00), (13, 1, 1, 'Leak management', 29.5, 38.00), (15, 1, 1, 'Rubber conservation', 29.2, 40.00),
(2, 8, 7, 'Dirt track tires', 25.0, 20.00);

INSERT INTO Official_Race (official_id, race_id) VALUES 
(1, 1), (2, 1), (4, 1), (1, 2), (4, 2), (3, 4), (5, 3), (6, 3), (5, 5), (7, 5), (5, 6), (1, 7), (4, 8), (4, 9), (1, 10), (5, 11), (6, 12);