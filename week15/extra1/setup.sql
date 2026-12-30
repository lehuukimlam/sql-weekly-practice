DROP TABLE IF EXISTS cum_sales;
DROP TABLE IF EXISTS cum_customers;

CREATE TABLE cum_customers (
  customer_id int PRIMARY KEY,
  customer_name text NOT NULL
);

CREATE TABLE cum_sales (
  sale_id int PRIMARY KEY,
  customer_id int NOT NULL REFERENCES cum_customers(customer_id),
  sale_day date NOT NULL,
  amount numeric(10,2) NOT NULL
);

INSERT INTO cum_customers (customer_id, customer_name) VALUES
  (1, 'An'),
  (2, 'Binh'),
  (3, 'Chi');

INSERT INTO cum_sales (sale_id, customer_id, sale_day, amount) VALUES
  (1, 1, '2026-12-01', 10.00),
  (2, 1, '2026-12-02', 5.00),
  (3, 1, '2026-12-03', 20.00),
  (4, 2, '2026-12-01', 7.00),
  (5, 2, '2026-12-03', 3.00),
  (6, 2, '2026-12-04', 8.00);
