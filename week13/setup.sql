-- Week 13: Hotel bookings - monthly scorecard per hotel (completion, cancellation, city share, rank)
DROP TABLE IF EXISTS hotel_booking_rooms, hotel_bookings, hotels, hotel_report_months CASCADE;

CREATE TABLE hotels (
  hotel_id   INT PRIMARY KEY,
  hotel_name TEXT NOT NULL,
  city       TEXT NOT NULL
);
INSERT INTO hotels VALUES
(1,'Harbour View','Sydney'),
(2,'Harbour View','Melbourne'),
(3,'Park Lane','Sydney'),
(4,'Riverside','Melbourne'),
(5,'Summit Lodge','Brisbane'),
(6,'Bayview','Brisbane'),
(7,'Bondi Beach','Sydney');

CREATE TABLE hotel_report_months (
  month_no    INT PRIMARY KEY,
  month_label TEXT NOT NULL,   -- YYYY-MM
  month_start DATE NOT NULL,
  month_end   DATE NOT NULL    -- inclusive: the whole of this day belongs to the month
);
INSERT INTO hotel_report_months VALUES
(1,'2026-11','2026-11-01','2026-11-30'),
(2,'2026-12','2026-12-01','2026-12-31');

-- one row per booking; total_amount is the full booking value (sum of its rooms)
CREATE TABLE hotel_bookings (
  booking_id   INT PRIMARY KEY,
  hotel_id     INT REFERENCES hotels(hotel_id),
  check_in_at  TIMESTAMP NOT NULL,
  status       TEXT NOT NULL,
  total_amount NUMERIC(10,2) NOT NULL
);
INSERT INTO hotel_bookings VALUES
(5001,1,'2026-10-29 15:00','completed',300.00),
(5002,1,'2026-11-05 14:00','completed',600.00),
(5003,1,'2026-11-12 15:00','cancelled',300.00),
(5004,1,'2026-11-20 14:00','no_show',280.00),
(5005,1,'2026-11-30 22:45',' completed',400.00),
(5006,1,'2026-12-04 14:00','COMPLETED',520.00),
(5007,1,'2026-12-15 14:00','cancelled ',260.00),
(5008,1,'2026-12-22 14:00','completed',380.00),
(5009,2,'2026-11-03 14:00','completed',500.00),
(5010,2,'2026-11-09 14:00','no_show',300.00),
(5011,2,'2026-11-17 14:00','completed ',550.00),
(5012,2,'2026-11-26 14:00','CANCELLED',400.00),
(5013,2,'2026-12-08 14:00','completed',650.00),
(5014,2,'2026-12-19 14:00','Completed',350.00),
(5015,3,'2026-11-07 14:00','completed',350.00),
(5016,3,'2026-11-23 14:00','Cancelled',150.00),
(5017,3,'2026-12-02 14:00','cancelled',220.00),
(5018,3,'2026-12-11 14:00','no_show',180.00),
(5019,3,'2026-12-28 14:00','CANCELLED',240.00),
(5020,4,'2026-10-30 14:00','completed',400.00),
(5021,4,'2026-11-11 14:00','Completed',620.00),
(5022,4,'2026-11-19 14:00','completed',380.00),
(5023,4,'2027-01-02 14:00','completed',500.00),
(5024,5,'2026-11-30 23:50','Cancelled',750.00),
(5025,5,'2026-12-06 14:00','completed',500.00),
(5026,5,'2026-12-17 14:00','completed',500.00),
(5027,6,'2026-12-13 14:00',' completed',420.00),
(5028,6,'2026-12-26 14:00','cancelled',200.00),
(5029,7,'2026-11-13 14:00','Cancelled',260.00),
(5030,7,'2026-12-09 14:00','Completed',560.00),
(5031,7,'2026-12-21 14:00','completed',340.00),
(5032,7,'2026-12-30 14:00','cancelled',150.00);

-- one row per booked room
CREATE TABLE hotel_booking_rooms (
  room_line_id INT PRIMARY KEY,
  booking_id   INT REFERENCES hotel_bookings(booking_id),
  room_type    TEXT NOT NULL,
  room_amount  NUMERIC(10,2) NOT NULL
);
INSERT INTO hotel_booking_rooms VALUES
(1,5001,'Standard',300.00),
(2,5002,'Suite',300.00),
(3,5002,'Suite',300.00),
(4,5003,'Standard',300.00),
(5,5004,'Standard',280.00),
(6,5005,'Deluxe',400.00),
(7,5006,'Deluxe',260.00),
(8,5006,'Deluxe',260.00),
(9,5007,'Standard',260.00),
(10,5008,'Standard',190.00),
(11,5008,'Standard',190.00),
(12,5009,'Deluxe',250.00),
(13,5009,'Deluxe',250.00),
(14,5010,'Standard',300.00),
(15,5011,'Suite',550.00),
(16,5012,'Deluxe',400.00),
(17,5013,'Suite',650.00),
(18,5014,'Standard',350.00),
(19,5015,'Deluxe',350.00),
(20,5016,'Standard',150.00),
(21,5017,'Standard',220.00),
(22,5018,'Standard',180.00),
(23,5019,'Standard',240.00),
(24,5020,'Deluxe',400.00),
(25,5021,'Suite',310.00),
(26,5021,'Suite',310.00),
(27,5022,'Standard',380.00),
(28,5023,'Deluxe',500.00),
(29,5024,'Suite',375.00),
(30,5024,'Suite',375.00),
(31,5025,'Deluxe',250.00),
(32,5025,'Deluxe',250.00),
(33,5026,'Deluxe',250.00),
(34,5026,'Deluxe',250.00),
(35,5027,'Deluxe',210.00),
(36,5027,'Deluxe',210.00),
(37,5028,'Standard',200.00),
(38,5029,'Standard',260.00),
(39,5030,'Suite',280.00),
(40,5030,'Suite',280.00),
(41,5031,'Standard',340.00),
(42,5032,'Standard',150.00);
