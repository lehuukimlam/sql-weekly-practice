# Week 14 review: new vs returning customers by acquisition channel × month

**Result:** 8/8 rows correct in values, columns and order. The only difference from the expected output: Referral 2026-11 `revenue` shows `0` instead of `0.00`, because `COALESCE(SUM(o.order_amount), 0)` falls back to the integer `0`, which drops the 2-decimal scale; `ROUND(..., 2)` keeps it. Level 63 → 64. Syntax scorecard: 1 slip (`o.line_amount` does not exist; the column is `order_amount`), ending a four-week run of 0.

**Done well**
- `CROSS JOIN` grid of channels × report months keeps Referral in 2026-11 with zeros.
- Items pre-aggregated per order (`SUM(qty)`), so no fan-out in `units_sold` or revenue.
- `TRIM(LOWER(status)) = 'completed'` in `WHERE` before the window function, so the `MIN(ordered_at) OVER (PARTITION BY customer_id)` first-order month ignores cancelled orders (customer 102's cancelled October order).
- `COUNT(DISTINCT CASE WHEN ...)` counts each customer once per month and splits new vs returning correctly.
- `NULLIF` gives NULL for `returning_share_pct` when there are no customers; `DENSE_RANK` partitioned by month; correct final `ORDER BY`.

**Logic / style to improve**
- Round money with `ROUND(..., 2)` so zero revenue displays as `0.00`.
- `customer_channels` joins `shop_channels` to bring `channel_name`, but that name is never used downstream (the grid already has it). A redundant join.
- `COALESCE(COUNT(DISTINCT o.order_id), 0)` is unnecessary: `COUNT` never returns NULL.
- `DATE_TRUNC('month', ...)` + `TO_CHAR` works because the report months are whole calendar months; joining on the helper table's `month_start` / `month_end` with a half-open range is the more general habit.
