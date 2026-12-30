DROP TABLE IF EXISTS lead_orders;
DROP TABLE IF EXISTS lead_customers;

CREATE TABLE lead_customers (
  customer_id int PRIMARY KEY,
  customer_name text NOT NULL
);

CREATE TABLE lead_orders (
  order_id int PRIMARY KEY,
  customer_id int NOT NULL REFERENCES lead_customers(customer_id),
  order_day date NOT NULL,
  amount numeric(10,2) NOT NULL
);

INSERT INTO lead_customers (customer_id, customer_name) VALUES
  (1, 'An'),
  (2, 'Binh'),
  (3, 'Chi'),
  (4, 'Dung');

INSERT INTO lead_orders (order_id, customer_id, order_day, amount) VALUES
  (101, 1, '2026-12-01', 20.00),
  (102, 1, '2026-12-04', 15.00),
  (103, 1, '2026-12-06', 30.00),
  (201, 2, '2026-12-02', 18.00),
  (202, 2, '2026-12-09', 22.00),
  (301, 3, '2026-12-03', 12.00),
  (401, 4, '2026-12-05', 25.00),
  (402, 4, '2026-12-05', 10.00),
  (403, 4, '2026-12-08', 16.00);
