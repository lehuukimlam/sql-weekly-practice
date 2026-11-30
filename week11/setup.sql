-- Week 11: Coffee chain daily sales + rolling 3-day average revenue
DROP TABLE IF EXISTS cafe_order_items, cafe_orders, cafe_stores, report_days CASCADE;

CREATE TABLE cafe_stores (
  store_id   INT PRIMARY KEY,
  store_name TEXT NOT NULL,
  city       TEXT NOT NULL
);
INSERT INTO cafe_stores VALUES
(1,'George St','Sydney'),
(2,'Bourke St','Melbourne'),
(3,'George St','Brisbane'),
(4,'Parramatta','Sydney');

CREATE TABLE report_days (
  report_date DATE PRIMARY KEY
);
INSERT INTO report_days VALUES
('2026-11-16'),('2026-11-17'),('2026-11-18'),('2026-11-19'),('2026-11-20');

CREATE TABLE cafe_orders (
  order_id   INT PRIMARY KEY,
  store_id   INT REFERENCES cafe_stores(store_id),
  ordered_at TIMESTAMP NOT NULL,
  status     TEXT NOT NULL,
  is_test    BOOLEAN NOT NULL
);
INSERT INTO cafe_orders VALUES
(1001,1,'2026-11-15 18:00','completed',false),
(1002,1,'2026-11-16 08:05','completed',false),
(1003,1,'2026-11-16 08:40','Completed',false),
(1004,1,'2026-11-16 12:10','cancelled',false),
(1005,1,'2026-11-17 09:00','completed',false),
(1006,1,'2026-11-18 07:30','completed',true),
(1007,1,'2026-11-19 10:15','completed',false),
(1008,1,'2026-11-20 23:30','completed',false),
(1009,2,'2026-11-16 09:00','completed',false),
(1010,2,'2026-11-17 13:00','Completed',false),
(1011,2,'2026-11-17 13:20','completed',false),
(1012,2,'2026-11-19 08:00','cancelled',false),
(1013,2,'2026-11-20 15:00','completed',false),
(1014,2,'2026-11-21 08:00','completed',false),
(1015,3,'2026-11-16 10:00','completed',false),
(1016,3,'2026-11-18 11:00','completed',false),
(1017,3,'2026-11-18 11:30','Completed',false),
(1018,3,'2026-11-20 09:00','cancelled',false),
(1019,4,'2026-11-17 08:00','completed',true);

-- No primary key on purpose: the POS sync sometimes inserts the same line twice.
CREATE TABLE cafe_order_items (
  order_id   INT REFERENCES cafe_orders(order_id),
  line_no    INT NOT NULL,
  product    TEXT NOT NULL,
  qty        INT NOT NULL,
  unit_price NUMERIC(6,2) NOT NULL
);
INSERT INTO cafe_order_items VALUES
(1001,1,'Latte',2,5.50),
(1002,1,'Latte',1,5.50),
(1002,2,'Croissant',1,4.50),
(1003,1,'Flat White',2,5.00),
(1004,1,'Mocha',1,6.00),
(1005,1,'Latte',2,5.50),
(1005,1,'Latte',2,5.50),
(1005,2,'Muffin',1,4.00),
(1006,1,'Latte',1,5.50),
(1007,1,'Cold Brew',1,6.50),
(1008,1,'Flat White',1,5.00),
(1008,2,'Banana Bread',1,4.50),
(1009,1,'Latte',3,5.50),
(1010,1,'Mocha',1,6.00),
(1010,2,'Croissant',2,4.50),
(1011,1,'Flat White',1,5.00),
(1011,1,'Flat White',1,5.00),
(1012,1,'Latte',1,5.50),
(1013,1,'Cold Brew',2,6.50),
(1013,2,'Muffin',1,4.00),
(1014,1,'Latte',1,5.50),
(1015,1,'Latte',2,5.50),
(1015,2,'Croissant',2,4.50),
(1016,1,'Flat White',1,5.00),
(1017,1,'Mocha',2,6.00),
(1017,2,'Banana Bread',1,4.50),
(1018,1,'Latte',1,5.50),
(1019,1,'Latte',10,5.50);
