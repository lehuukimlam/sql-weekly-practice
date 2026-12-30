# Week 15 extra 1 review: running sales total per customer

**Result:** 6/6 rows correct in values, row order, and column order. The only difference: the last column is aliased `cumulative_sales` instead of `running_amount`. Extra drill, so the level stays 64. Syntax scorecard: 2.

Syntax slips:
- First run: `LEFT JOIN cum_customers c` had no `ON`, so Postgres reported `syntax error at or near "ORDER"`.
- Next run: `s.sales_day` does not exist. The column is `s.sale_day`.

**Done well**
- `SUM(s.amount) OVER (PARTITION BY s.customer_id ORDER BY s.sale_day)` is the running total per customer, in day order.
- No `ROWS BETWEEN` is needed: with `ORDER BY`, the default frame is from the start of the partition through the current row.
- `PARTITION BY customer_id` is safer than partitioning by name.
- Starting from `cum_sales` correctly leaves out Chi, who has no sales.
- Final `ORDER BY customer_id, sale_day` is correct.

**To improve**
- Match the requested output name `running_amount`.
- `LEFT JOIN` matches `INNER JOIN` here because every sale has a customer. It is not wrong, but it is not needed to keep unmatched rows.
