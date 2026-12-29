DROP TABLE IF EXISTS streak_active_weeks;
DROP TABLE IF EXISTS streak_customers;

CREATE TABLE streak_customers (
  customer_id int PRIMARY KEY,
  customer_name text NOT NULL
);

CREATE TABLE streak_active_weeks (
  customer_id int NOT NULL REFERENCES streak_customers(customer_id),
  week_no int NOT NULL,
  PRIMARY KEY (customer_id, week_no)
);

INSERT INTO streak_customers (customer_id, customer_name) VALUES
  (1, 'An'),
  (2, 'Binh'),
  (3, 'Chi'),
  (4, 'Dung'),
  (5, 'Em');

INSERT INTO streak_active_weeks (customer_id, week_no) VALUES
  (1, 1), (1, 2), (1, 3), (1, 5), (1, 6),
  (2, 2), (2, 3), (2, 4), (2, 5),
  (3, 1), (3, 3), (3, 5), (3, 6),
  (4, 1), (4, 2), (4, 4), (4, 5);
