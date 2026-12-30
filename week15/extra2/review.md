# Week 15 extra 2 review: next order day with LEAD

**Result:** 9/9 rows correct in values, column names, and column order. Extra drill, so the level stays 64. Syntax scorecard: 1.

Syntax slip: `DATE_DIFF(...)` is BigQuery. In PostgreSQL, subtracting two `date` values already returns the number of days. The error was `column "day" does not exist`.

**Done well**
- `LEAD(o.order_day) OVER w` returns the next order day of the same customer.
- `WINDOW w AS (PARTITION BY o.customer_id ORDER BY o.order_day)` names the window once and reuses it for both `next_order_day` and `days_to_next`.
- `LEAD(o.order_day) OVER w - o.order_day` gives the day gap. The last order of each customer stays NULL.
- The join was corrected to `c.customer_id = o.customer_id`.

**To improve**
- The window orders by `o.order_day` only. The brief says that when two orders share a day, the smaller `order_id` comes first, so the window should be `ORDER BY o.order_day, o.order_id`. On this data the result was still correct, but `order_day` alone does not guarantee the order of same-day rows.
- There is no final `ORDER BY`. This run happened to match the requested order, but without `ORDER BY` the row order is not guaranteed.
- First attempt joined `ON o.customer_id = o.customer_id`, which is always true, so each order was matched to all 4 customers and the result had 36 rows. That was a logic error, not a syntax error.
