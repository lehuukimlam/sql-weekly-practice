DROP TABLE IF EXISTS order_items, orders, customers, channels CASCADE;
CREATE TABLE channels (channel_id int PRIMARY KEY, channel_name text);
CREATE TABLE customers (customer_id int PRIMARY KEY, customer_name text, channel_id int REFERENCES channels);
CREATE TABLE orders (order_id int PRIMARY KEY, customer_id int REFERENCES customers, ordered_at timestamp, status text);
CREATE TABLE order_items (item_id int PRIMARY KEY, order_id int REFERENCES orders, quantity int, unit_price numeric(8,2));
INSERT INTO channels VALUES (1,'Organic'),(2,'Paid'),(3,'Referral');
INSERT INTO customers VALUES
(1,'Ana',1),(2,'Ben',1),(3,'Cam',1),(4,'Ivy',1),
(5,'Dan',2),(6,'Eve',2),(7,'Ken',2),(8,'Fay',2),
(9,'Gia',3),(10,'Hugo',3);
INSERT INTO orders VALUES
(101,4,'2026-08-10 11:00:00','cancelled'),
(102,7,'2026-08-02 09:00:00','cancelled'),
(103,1,'2026-08-05 14:20:00','completed'),
(104,2,'2026-08-18 10:00:00','completed'),
(105,5,'2026-08-07 16:00:00','completed'),
(106,3,'2026-09-03 12:00:00','completed'),
(107,1,'2026-09-12 15:00:00','completed'),
(108,2,'2026-09-20 11:00:00','completed'),
(109,2,'2026-09-28 18:00:00','completed'),
(110,6,'2026-09-15 13:00:00','completed'),
(111,7,'2026-09-25 17:00:00','completed'),
(112,9,'2026-09-08 10:00:00','completed'),
(113,1,'2026-09-30 20:00:00','cancelled'),
(114,1,'2026-10-08 11:00:00','completed'),
(115,8,'2026-10-04 09:30:00','completed'),
(116,6,'2026-10-20 14:00:00','completed'),
(117,10,'2026-10-12 16:45:00','completed'),
(118,3,'2026-10-10 12:00:00','completed'),
(119,8,'2026-11-06 10:00:00','cancelled'),
(120,10,'2026-11-15 13:00:00','completed');
INSERT INTO order_items VALUES
(1,101,1,999.00),
(2,102,2,200.00),
(3,103,2,50.00),
(4,103,1,50.00),
(5,104,1,200.00),
(6,105,1,180.00),
(7,105,2,60.00),
(8,106,3,30.00),
(9,107,1,80.00),
(10,108,1,25.00),
(11,109,1,15.00),
(12,110,1,70.00),
(13,110,2,25.00),
(14,111,4,20.00),
(15,112,1,75.00),
(16,113,5,100.00),
(17,114,2,30.00),
(18,115,1,40.00),
(19,115,1,70.00),
(20,116,1,50.00),
(21,117,1,95.00),
(22,118,1,30.00),
(23,118,2,20.00),
(24,119,1,200.00),
(25,120,1,45.00);
DROP TABLE IF EXISTS cohort_months; DROP TABLE IF EXISTS month_offsets;
CREATE TABLE cohort_months (month_start date PRIMARY KEY);
INSERT INTO cohort_months VALUES ('2026-08-01'),('2026-09-01'),('2026-10-01');
CREATE TABLE month_offsets (month_offset int PRIMARY KEY);
INSERT INTO month_offsets VALUES (0),(1),(2);
