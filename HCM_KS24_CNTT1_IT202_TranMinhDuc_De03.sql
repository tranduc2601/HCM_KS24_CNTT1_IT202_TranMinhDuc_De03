##HCM_KS24_CNTT1_IT202_TranMinhDuc_De03


-- Tạo DB
DROP DATABASE IF EXISTS HotelBooking;
CREATE DATABASE HotelBooking;
USE HotelBooking;

## PHẦN 1: THIẾT KẾ CSDL & CHÈN DỮ LIỆU (25 ĐIỂM)
-- Tạo Tables
CREATE TABLE Guests (
    guest_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone_number VARCHAR(20),
    loyalty_points INT DEFAULT 0 CHECK (loyalty_points >= 0)
);

CREATE TABLE Guest_Profiles (
    profile_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    address VARCHAR(255),
    date_of_birth DATE,
    national_id VARCHAR(20) UNIQUE NOT NULL,
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id) ON DELETE CASCADE
);

CREATE TABLE Rooms (
    room_id INT PRIMARY KEY AUTO_INCREMENT,
    room_name VARCHAR(50) NOT NULL,
    room_type VARCHAR(50),
    price_per_night DECIMAL(15, 2) CHECK (price_per_night >= 0),
    room_status VARCHAR(20)
);

CREATE TABLE Bookings (
    booking_id INT PRIMARY KEY AUTO_INCREMENT,
    guest_id INT,
    room_id INT, 
    check_in_date DATETIME,
    check_out_date DATETIME,
    total_charge DECIMAL(15, 2),
    booking_status VARCHAR(20),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP, 
    FOREIGN KEY (guest_id) REFERENCES Guests(guest_id),
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);

CREATE TABLE Room_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    room_id INT,
    action_type VARCHAR(50),
    change_note TEXT,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (room_id) REFERENCES Rooms(room_id)
);


-- Thêm dữ liệu
INSERT INTO Guests (guest_id, full_name, email, phone_number, loyalty_points) VALUES
(1, 'Nguyen Van A', 'anv@gmail.com', '0901234567', 150),
(2, 'Tran Thi B', 'btt@gmail.com', '09012345678', 500),
(3, 'Le Van C', 'cle@yahoo.com', '0922334455', 0),
(4, 'Pham Thi D', 'dpham@hotmail.com', '0933445566', 1000),
(5, 'Hoang Van E', 'ehoang@gmail.com', '944556677', 20);

INSERT INTO Guest_Profiles (profile_id, guest_id, address, date_of_birth, national_id) VALUES
(101, 1, '123 Le Loi, Q1, HCM', '1990-05-15', '12345'),
(102, 2, '456 Nguyen Hue, Q1, HCM', '1985-10-20', '23456'),
(103, 3, '789 Phan Chu Trinh, Da Nang', '1995-12-01', '34567'),
(104, 4, '101 Hoang Hoa Tham, Ha Noi', '1988-03-25', '45678'),
(105, 5, '202 Tran Hung Dao, Can Tho', '2000-07-10', '56789');

INSERT INTO Rooms (room_id, room_name, room_type, price_per_night, room_status) VALUES
(1, 'Room 101', 'Standard', 10, 'Available'),
(2, 'Room 202', 'Deluxe', 5, 'Occupied'),
(3, 'Room 303', 'Suite', 50, 'Available'),
(4, 'Room 104', 'Standard', 0, 'Occupied'),
(5, 'Room 205', 'Deluxe', 20, 'Maintenance');

INSERT INTO Bookings (booking_id, guest_id, room_id, check_in_date, check_out_date, total_charge, booking_status) VALUES
(1001, 1, 1, '2023-11-15 10:30:00', '2023-11-18 12:00:00', 35500000, 'Completed'),
(1002, 2, 2, '2023-12-01 14:20:00', '2023-12-04 12:00:00', 28000000, 'Completed'),
(1003, 1, 3, '2024-01-10 09:15:00', '2024-01-11 12:00:00', 500000, 'Pending'),
(1004, 3, 4, '2023-05-20 16:45:00', '2023-05-22 12:00:00', 7000000, 'Cancelled'),
(1005, 4, 5, '2024-01-18 11:00:00', '2024-01-20 12:00:00', 1200000, 'Completed');

INSERT INTO Room_Log (log_id, room_id, action_type, change_note, logged_at) VALUES
(1, 1, 'Check-in', 'Guest checked in', '2023-10-01 08:00:00'),
(2, 1, 'Check-out', 'Guest checked out', '2023-11-15 10:35:00'),
(3, 4, 'Maintenance', 'Room reported as damaged', '2023-11-20 15:00:00'),
(4, 2, 'Check-in', 'New guest arrival', '2023-11-25 09:00:00'),
(5, 3, 'Maintenance', 'Schedule maintenance', '2023-12-01 13:00:00');

UPDATE Guests 
SET loyalty_points = loyalty_points + 200 
WHERE email LIKE '%@gmail.com';

DELETE FROM Room_Log 
WHERE logged_at < '2023-11-10';



## PHẦN 2: TRUY VẤN DỮ LIỆU CƠ BẢN (15 ĐIỂM)
-- C1
SELECT room_name, price_per_night, room_status
FROM Rooms
WHERE price_per_night > 1000000 
   OR room_status = 'Maintenance' 
   OR room_type = 'Suite';
   
-- C2
SELECT full_name, email
FROM Guests
WHERE email LIKE '%@gmail.com' 
  AND loyalty_points BETWEEN 50 AND 300;
  
-- C3
SELECT * FROM Bookings
ORDER BY total_charge DESC
LIMIT 3 OFFSET 1;



## PHẦN 3: TRUY VẤN DỮ LIỆU NÂNG CAO (20 ĐIỂM)
-- C1
SELECT 
    g.full_name,
    gp.national_id,
    b.booking_id,
    b.check_in_date,
    b.total_charge
FROM Bookings b
JOIN Guests g ON b.guest_id = g.guest_id
JOIN Guest_Profiles gp ON g.guest_id = gp.guest_id;

-- C2
SELECT g.full_name, SUM(b.total_charge) as total_spent
FROM Guests g
JOIN Bookings b ON g.guest_id = b.guest_id
WHERE b.booking_status = 'Completed'
GROUP BY g.guest_id, g.full_name
HAVING SUM(b.total_charge) > 20000000;

-- C3
SELECT * FROM Rooms 
WHERE price_per_night = (
    SELECT MAX(r.price_per_night)
    FROM Rooms r
    JOIN Bookings b ON r.room_id = b.room_id
    WHERE b.booking_status = 'Completed'
);



##PHẦN 4: INDEX VÀ VIEW (10 ĐIỂM)
-- C1
CREATE INDEX idx_booking_status_date ON Bookings(booking_status, created_at);

-- C2
CREATE VIEW vw_guest_booking_stats AS
SELECT 
    g.full_name AS Guest_Name,
    COUNT(b.booking_id) AS Total_Bookings,
    SUM(CASE WHEN b.booking_status != 'Cancelled' THEN b.total_charge ELSE 0 END) AS Total_Payment
FROM Guests g
LEFT JOIN Bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.full_name;



## PHẦN 5: TRIGGER (10 ĐIỂM)
-- C1
DELIMITER //
CREATE TRIGGER trg_after_update_booking_status
AFTER UPDATE ON Bookings
FOR EACH ROW
BEGIN
    IF NEW.booking_status = 'Completed' AND OLD.booking_status <> 'Completed' THEN
        INSERT INTO Room_Log (room_id, action_type, change_note, logged_at)
        VALUES (NEW.room_id, 'Check-out', 'Booking Completed', NOW());
    END IF;
END //
DELIMITER ;

-- C2
DELIMITER //
CREATE TRIGGER trg_update_loyalty_points
AFTER INSERT ON Bookings
FOR EACH ROW
BEGIN
    DECLARE points_to_add INT;
    IF NEW.booking_status = 'Completed' THEN
        SET points_to_add = FLOOR(NEW.total_charge / 1000000) * 2;
        UPDATE Guests 
        SET loyalty_points = loyalty_points + points_to_add
        WHERE guest_id = NEW.guest_id;
    END IF;
END //
DELIMITER ;




-- Test
## PHẦN 6: STORED PROCEDURE (20 ĐIỂM)
-- C1
DROP PROCEDURE IF EXISTS sp_get_room_status;
DELIMITER //
CREATE PROCEDURE sp_get_room_status(IN tmp_room_id INT)
BEGIN
	DECLARE rm_status VARCHAR(20);
	SELECT room_id INTO rm_status FROM Rooms WHERE room_id = tmp_room_id; 
--  Đề
-- 'Phòng trống' nếu room_status = 'Available'​
-- 'Đang có khách' nếu room_status = 'Occupied'​
-- 'Bảo trì' nếu room_status = 'Maintenance'

	IF rm_status = 'Available' THEN 
        SELECT 'Phòng trống' AS Message;

    ELSEIF rm_status = 'Occupied' THEN 
        SELECT 'Đang có khách' AS Message;

    ELSEIF rm_status = 'Maintenance' THEN 
        SELECT 'Bảo trì' AS Message;
    ELSE 	
        SELECT 'Không tìm thấy phòng' AS Message;
    END IF;
END//
DELIMITER ;

-- Test2
-- C2
DELIMITER //
CREATE PROCEDURE sp_cancel_booking(IN tmp_booking_id INT)
BEGIN
		-- ZZZ
END //
DELIMITER ;