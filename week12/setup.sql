-- Week 12: Logistics depots, weekly delivered shipments + week-over-week revenue change
DROP TABLE IF EXISTS parcels, shipments, depots, fiscal_weeks CASCADE;

CREATE TABLE depots (
  depot_id   INT PRIMARY KEY,
  depot_name TEXT NOT NULL,
  state      TEXT NOT NULL
);
INSERT INTO depots VALUES
(1,'Central','NSW'),
(2,'Central','VIC'),
(3,'Airport','QLD'),
(4,'Northgate','NSW'),
(5,'Harbour','WA');

CREATE TABLE fiscal_weeks (
  week_no    INT PRIMARY KEY,
  week_label TEXT NOT NULL,
  week_start DATE NOT NULL,
  week_end   DATE NOT NULL   -- inclusive: the whole of this day belongs to the week
);
INSERT INTO fiscal_weeks VALUES
(1,'FW45','2026-11-04','2026-11-10'),
(2,'FW46','2026-11-11','2026-11-17'),
(3,'FW47','2026-11-18','2026-11-24'),
(4,'FW48','2026-11-25','2026-12-01');

CREATE TABLE shipments (
  shipment_id  INT PRIMARY KEY,
  depot_id     INT REFERENCES depots(depot_id),
  shipped_at   TIMESTAMP NOT NULL,
  status       TEXT NOT NULL,
  shipping_fee NUMERIC(8,2) NOT NULL   -- one fee per shipment
);
INSERT INTO shipments VALUES
(101,1,'2026-11-03 16:00','delivered',20.00),
(102,1,'2026-11-04 09:00','delivered',25.00),
(103,1,'2026-11-06 14:30','Delivered',30.00),
(104,1,'2026-11-10 23:15',' delivered',18.00),
(105,1,'2026-11-12 10:00','failed',22.00),
(106,1,'2026-11-13 08:00','delivered',40.00),
(107,1,'2026-11-19 11:00','DELIVERED',35.00),
(108,1,'2026-11-26 09:30','delivered',28.00),
(109,1,'2026-12-01 22:00','delivered ',15.00),
(110,2,'2026-11-05 10:00','delivered',50.00),
(111,2,'2026-11-08 12:00','returned',45.00),
(112,2,'2026-11-11 00:00','delivered',32.00),
(113,2,'2026-11-14 15:00','Delivered',27.50),
(114,2,'2026-11-18 09:00','delivered',60.00),
(115,2,'2026-11-24 23:59','delivered',21.00),
(116,2,'2026-11-25 08:00','delivered',19.00),
(117,3,'2026-11-09 13:00','delivered',44.00),
(118,3,'2026-11-16 10:00','delivered',38.00),
(119,3,'2026-11-17 17:00','Delivered',12.00),
(120,3,'2026-11-21 09:00','failed',33.00),
(121,3,'2026-11-27 16:00','delivered',55.00),
(122,3,'2026-12-02 08:00','delivered',30.00),
(123,4,'2026-11-20 10:00','delivered',24.00),
(124,4,'2026-11-22 10:00','Delivered',26.00),
(125,4,'2026-11-29 10:00',' DELIVERED',36.00),
(126,5,'2026-11-07 10:00','failed',70.00),
(127,5,'2026-12-03 10:00','delivered',20.00),
(128,5,'2026-11-02 10:00','delivered',20.00);

-- one row per physical parcel; shipment 114 has no parcel rows (not synced yet)
CREATE TABLE parcels (
  parcel_id   INT PRIMARY KEY,
  shipment_id INT REFERENCES shipments(shipment_id)
);
INSERT INTO parcels VALUES
(1,101),
(2,102),(3,102),
(4,103),
(5,104),(6,104),(7,104),
(8,105),(9,105),
(10,106),(11,106),
(12,107),
(13,108),(14,108),
(15,109),
(16,110),(17,110),
(18,111),
(19,112),(20,112),(21,112),
(22,113),
(23,115),(24,115),
(25,116),
(26,117),(27,117),
(28,118),
(29,119),
(30,120),
(31,121),(32,121),(33,121),
(34,122),
(35,123),(36,123),
(37,124),
(38,125),(39,125),
(40,126),
(41,127),
(42,128);
