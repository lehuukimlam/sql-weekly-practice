-- Week 14: Online shop - new vs returning customers per acquisition channel x month
DROP TABLE IF EXISTS shop_order_items, shop_orders, shop_customers, shop_channels, shop_report_months CASCADE;

CREATE TABLE shop_channels (
  channel_id   INT PRIMARY KEY,
  channel_name TEXT NOT NULL
);
INSERT INTO shop_channels VALUES
(1,'Organic Search'),
(2,'Paid Social'),
(3,'Email'),
(4,'Referral');

CREATE TABLE shop_report_months (
  month_no    INT PRIMARY KEY,
  month_label TEXT NOT NULL,
  month_start DATE NOT NULL,
  month_end   DATE NOT NULL   -- inclusive: the whole of this day belongs to the month
);
INSERT INTO shop_report_months VALUES
(1,'2026-11','2026-11-01','2026-11-30'),
(2,'2026-12','2026-12-01','2026-12-31');

CREATE TABLE shop_customers (
  customer_id INT PRIMARY KEY,
  channel_id  INT NOT NULL REFERENCES shop_channels(channel_id),
  signup_at   TIMESTAMP NOT NULL
);
INSERT INTO shop_customers VALUES
(101,1,'2026-08-14 09:12'),
(102,1,'2026-10-02 18:40'),
(103,1,'2026-11-03 12:05'),
(104,2,'2026-09-20 20:15'),
(105,2,'2026-11-10 08:30'),
(106,2,'2026-11-21 22:10'),
(107,3,'2026-07-05 10:00'),
(108,3,'2026-11-15 16:45'),
(109,3,'2026-12-01 11:20'),
(110,4,'2026-10-28 14:00'),
(111,4,'2026-12-06 19:35'),
(112,1,'2026-12-12 13:50');

CREATE TABLE shop_orders (
  order_id     INT PRIMARY KEY,
  customer_id  INT NOT NULL REFERENCES shop_customers(customer_id),
  ordered_at   TIMESTAMP NOT NULL,
  status       TEXT NOT NULL,
  order_amount NUMERIC(10,2) NOT NULL
);
INSERT INTO shop_orders VALUES
(9001,101,'2026-09-02 10:15','completed',120.00),
(9002,101,'2026-11-06 19:22','completed',80.00),
(9003,101,'2026-12-03 21:05',' Completed',95.00),
(9004,102,'2026-10-05 13:40','cancelled',60.00),
(9005,102,'2026-11-12 17:30','completed',150.00),
(9006,102,'2026-11-27 20:10','completed',45.00),
(9007,103,'2026-11-04 09:55','CANCELLED',70.00),
(9008,103,'2026-11-18 18:05','completed ',110.00),
(9009,103,'2026-12-09 12:44','completed',65.00),
(9010,104,'2026-10-22 15:18','COMPLETED',200.00),
(9011,104,'2026-11-09 11:02','completed',130.00),
(9012,104,'2026-12-14 16:37','cancelled',90.00),
(9013,105,'2026-11-11 10:26','completed',75.00),
(9014,105,'2026-12-30 23:40','Completed',85.00),
(9015,106,'2026-11-22 14:50','cancelled ',55.00),
(9016,106,'2026-12-05 19:15',' completed',140.00),
(9017,107,'2026-08-19 08:45','completed',90.00),
(9018,107,'2026-11-30 23:15','completed',100.00),
(9019,108,'2026-11-16 20:30','completed',50.00),
(9020,108,'2026-11-29 13:12','COMPLETED ',40.00),
(9021,109,'2026-12-02 17:08','completed',180.00),
(9022,109,'2026-12-19 21:50','completed',60.00),
(9023,110,'2026-11-02 12:33','cancelled',100.00),
(9024,110,'2026-12-11 18:27','Cancelled',80.00),
(9025,111,'2026-12-07 15:41','completed',120.00),
(9026,112,'2026-12-13 10:19','completed',70.00),
(9027,112,'2027-01-02 09:05','completed',55.00),
(9028,101,'2026-12-28 22:14','cancelled',30.00),
(9029,107,'2026-12-21 11:36',' completed ',45.00);

CREATE TABLE shop_order_items (
  item_id    INT PRIMARY KEY,
  order_id   INT NOT NULL REFERENCES shop_orders(order_id),
  product    TEXT NOT NULL,
  qty        INT NOT NULL,
  line_amount NUMERIC(10,2) NOT NULL
);
INSERT INTO shop_order_items VALUES
(1,9001,'Kettle',1,120.00),
(2,9002,'Mug',2,40.00),
(3,9002,'Mug',2,40.00),
(4,9003,'Pan',1,95.00),
(5,9004,'Mug',3,60.00),
(6,9005,'Blender',1,150.00),
(7,9006,'Mug',1,20.00),
(8,9006,'Plate',1,25.00),
(9,9007,'Kettle',1,70.00),
(10,9008,'Pan',2,110.00),
(11,9009,'Mug',1,20.00),
(12,9009,'Plate',1,25.00),
(13,9009,'Bowl',1,20.00),
(14,9010,'Blender',1,150.00),
(15,9010,'Kettle',1,50.00),
(16,9011,'Pan',1,80.00),
(17,9011,'Pan',1,50.00),
(18,9012,'Blender',1,90.00),
(19,9013,'Mug',3,75.00),
(20,9014,'Kettle',1,85.00),
(21,9015,'Plate',2,55.00),
(22,9016,'Blender',1,140.00),
(23,9017,'Pan',1,90.00),
(24,9018,'Kettle',1,60.00),
(25,9018,'Mug',2,40.00),
(26,9019,'Bowl',2,50.00),
(27,9020,'Mug',2,40.00),
(28,9021,'Blender',1,150.00),
(29,9021,'Plate',1,30.00),
(30,9022,'Mug',3,60.00),
(31,9023,'Kettle',1,100.00),
(32,9024,'Pan',1,80.00),
(33,9025,'Pan',1,70.00),
(34,9025,'Bowl',2,50.00),
(35,9026,'Mug',2,40.00),
(36,9026,'Bowl',1,30.00),
(37,9027,'Plate',2,55.00),
(38,9028,'Mug',1,30.00),
(39,9029,'Bowl',1,20.00),
(40,9029,'Mug',1,25.00);
