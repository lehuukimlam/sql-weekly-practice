# Recurring mistakes

A running list of slips that showed up in more than one week, plus a few one-offs that became later targets. Only weeks confirmed in the session reviews are listed.

## Logic

### Grain and fan-out

Joining a parent to a one-to-many child (items, refunds, tips, lesson completions) multiplies rows and inflates totals unless the child is collapsed first.

- **Week 1:** The early CTEs grouped by city (or left line totals unaveraged). The FINAL query fixed this with an order-grain `SUM`.
- **Week 2:** A leftover line-level `GROUP BY` / `SUM` in `fact` was redundant once the next CTE summed to order grain. Numbers still matched.
- **Week 3:** Part 1 FINAL pre-aggregated items and refunds per order, which was the point of the exercise (order 201 has two refunds; order 205 has three items).
- **Weeks 5, 7, 8:** Completions, tips, and refunds were pre-aggregated in the FINAL queries. Keep doing this.
- **Week 9:** `order_items` was pre-aggregated per order before joining to orders, so there was no fan-out.
- **Week 11:** `SELECT DISTINCT order_id, line_no, qty, unit_price` omitted the `product` column. The brief says "fully identical rows" means every column of the row must match; leaving `product` out can merge distinct lines (e.g. two different products on the same `line_no`) and understates revenue. Dedup with all columns: `order_id, line_no, product, qty, unit_price`.

### `LEFT JOIN` + `WHERE` on the right table

A filter on the right-hand table in `WHERE` drops the unmatched left rows (`NULL` is not true), so the join behaves like an inner join. Put those filters in `ON` if you need to keep the left rows, or use a plain `JOIN` if you don’t.

- **Week 2:** `LEFT JOIN` plus `WHERE o.status = 'completed'` behaved like an inner join.
- **Week 3:** Part 1 used `WHERE o.cuisine IS NOT NULL` after a `LEFT JOIN` (an inner join with extra steps). Part 2 was built to drill this: `WHERE o.status = 'completed'` hid Sushi Go.
- **Week 4:** Filters lived in a pre-filtered metrics CTE, then teams were `LEFT JOIN`ed on. The intended habit is filters in the last `ON` clause.
- **Week 6:** A `FULL JOIN` plus `WHERE p.paid_at >= …` turned back into a plain join.
- **Week 10:** `LEFT JOIN user_camp` then `WHERE campaign_name IS NOT NULL` in `user_stage_times` effectively became an inner join. The unmatched left rows (internal users already filtered) were dropped by the `WHERE`, which was the intended result here, but the pattern is fragile.

### `COUNT(*)` vs `COUNT(col)` vs `COUNT(DISTINCT …)`

- **Week 3 Part 2:** After a correct `LEFT JOIN`, `COUNT(*)` would count the NULL-padded row as 1. `COUNT(o.order_id)` gives 0. `COALESCE(COUNT(*), 0)` does nothing because `COUNT` never returns `NULL`.
- **Week 4:** `COUNT(DISTINCT resolved_at)` counts distinct dates, not tickets. It only matched because no two tickets in a team shared a resolved date. Use `COUNT(ticket_id)`. `COUNT(DISTINCT agent_id)` is safer than counting names.
- **Week 5:** `COUNT(student_id)` counted enrolment rows, so SQL Basics showed 3 unique students instead of 2. Needs `COUNT(DISTINCT student_id)`.

### “Every X in every Y” needs a grid

Start from `CROSS JOIN` of the dimensions, then `LEFT JOIN` the facts.

- **Week 6:** No plan × month grid. Student’s September row only existed because of a failed payment. Removing that payment dropped the row and broke October’s `prev_month_revenue`.
- **Week 7:** The city × week grid was built on purpose (Perth 2026-10-12 showed zeros).
- **Week 8:** The region × month grid was written unprompted.
- **Week 9:** The channel × cohort month × offset grid was built with `CROSS JOIN` on the first try.
- **Week 11 (positive):** The store × day grid was built correctly with `CROSS JOIN cafe_stores … report_days` on the first attempt — the week-6 missing-grid mistake is now reliably fixed.

### NULLs sort first under `DESC`

`COALESCE` (or `NULLS LAST`) has to sit inside the `RANK` / `ORDER BY` expression, not only on the displayed column.

- **Week 5:** `COALESCE` was applied to the displayed metrics, then `RANK` used a column that could still be `NULL` (and, in the FINAL, the wrong column). After review, `RANK` used `COALESCE(m.sept_enrollments, 0) DESC`.
- **Week 6:** `COALESCE` went into the CTE before `LAG` and `DENSE_RANK`, so the rank was correct (after a nudge).
- **Week 7:** A first `DESC` rank put Perth (no tips that week) at 1 until `tip_total` was 0-filled before the rank.
- **Week 8:** `DENSE_RANK … ORDER BY COALESCE(refund_pct, 0) DESC` stopped empty regions from ranking 1, but a real 0% would then tie with “no billing”. Safer: `ORDER BY refund_pct DESC NULLS LAST`.
- **Week 9:** `DENSE_RANK … ORDER BY retention_pct DESC NULLS LAST` on the first try, so a real 0.0 ranked before `NULL`.

### Window function settings

- **Week 2:** Early drafts put `GROUP BY` inside `OVER`, or used `COUNT` / `FIRST_VALUE` where `ROW_NUMBER` / `LAG` belonged. The FINAL window clauses were correct. Part 2: without `PARTITION BY customer_id`, order 103 gets `order_number` 2.
- **Week 6:** `revenue_rank` was briefly sorted `DESC` in the outer `ORDER BY`.
- **Week 7:** `LAG()` with no argument; `LAG` ordered by `completed_deliveries` instead of `week_start`.
- **Week 8:** Early `mom_pct` was missing parentheses (`net - prev * 100 / prev`) and was rounded to 0 decimals; the FINAL fixed both. `LAG` / rank arguments were otherwise in place.
- **Week 12:** `LAG(revenue) OVER (…)` written four times inside a single `CASE` expression for `wow_change_pct`. Cleaner: add a CTE step that selects `LAG(revenue) OVER (PARTITION BY depot_id ORDER BY week_start) AS prev_rev`, then in the final SELECT use `ROUND((revenue - prev_rev) * 100.0 / NULLIF(prev_rev, 0), 1)` — one LAG call, no CASE needed.

### Exact output shape

Column order, names, types, and the outer `ORDER BY` are part of the brief.

- **Week 2:** Final `SELECT` omitted `order_id`; no outer `ORDER BY`.
- **Week 3 Part 2:** `ORDER BY` sat inside the CTE, so the result was not guaranteed to be sorted.
- **Week 4:** `resolved_ticket` instead of `resolved_tickets`; `team_name DESC` instead of A–Z.
- **Week 5:** `title` before `category`; still swapped after the post-review numeric fixes.
- **Week 6:** Column named `change` instead of `revenue_change`; `month_start` came out as a timestamp, not a date.
- **Week 7:** `week_start` before `city_name`.
- **Week 8:** Month needed to be `YYYY-MM` text (fixed in the FINAL). Three `prev_net` cells were `0` instead of `NULL`.
- **Week 9:** Missed the `activity_month` column; `cohort_month` left as a timestamp instead of `YYYY-MM` text; sorted by `channel_name` before `month_offset` instead of the brief's order.
- **Week 10:** No output shape issues this week; all columns, types, and sort order matched.

### Safe division and NULL vs 0

Prefer `ROUND(x::numeric / NULLIF(y, 0), 1)`. Don’t turn a missing value into `0` if the brief wants `NULL`, and don’t turn a real `0` into `NULL`.

- **Week 5:** The average worked because `SUM` was already numeric.
- **Week 7:** `tips_per_delivery` had no `NULLIF` and no `::numeric`.
- **Week 8:** `net` used `COALESCE(SUM(amount), 0) - COALESCE(SUM(refund_all), 0)`, so months with no invoices became `0` instead of `NULL`, which put `0` in `prev_net` for WA Sep, QLD Oct, and WA Oct. `NULLIF(COALESCE(refund_pct, 0), 0)` would also hide a real 0% refund rate. A `CASE` that nulls `mom_pct` when the current `net = 0` would be wrong for a genuine 100% refund (that month should be −100%).
- **Week 9:** Revenue was `COALESCE`d to 0 (had it right as `NULL` in the draft before FINAL). `retention_pct` was a 0–1 fraction rounded to 4 decimals instead of a percentage rounded to 1 decimal (`× 100`, `ROUND(…, 1)`).
- **Week 10:** `signup_rate_pct` and `paid_rate_pct` were briefly `COALESCE`d to `0.0` instead of `NULL` when the denominator was 0. Self-corrected after seeing Email Newsletter show `0.0`; fixed to `NULLIF`-based `NULL` without a nudge. First week where the NULL-vs-0 habit was caught and fixed independently.
- **Week 14:** `COALESCE(SUM(order_amount), 0)` shows `0` instead of `0.00` for a channel with no orders; the fallback integer `0` drops the 2-decimal scale. Wrap with `ROUND(..., 2)` to keep the display `0.00`.

### Reading the brief as a checklist

- **Week 2:** Missed a required column and the sort.
- **Week 4:** Almost filtered on the wrong date column during drafts (`resolved_at` vs `created_at`); the FINAL used `created_at`.
- **Week 6:** Date filter was hardcoded and open-ended (`paid_at >= '2026-08-01'` with no upper bound) instead of coming from `report_months`.
- **Week 10:** Typos in event name values (`'visitor'`, `'trial'`) in early `CASE WHEN` expressions gave silently wrong counts. `SELECT DISTINCT event_name FROM events` before writing the CASE expressions catches this immediately.
- **Week 11:** Date range hardcoded again (`ordered_at >= TIMESTAMP '2026-11-16 …' AND … < TIMESTAMP '2026-11-21 …'`) instead of joining `ordered_at::date = report_date` against the provided `report_days` table (repeat of week 6).
- **Week 11:** `status IN ('Completed','completed')` enumerates known cases and breaks if a third variant appears. Run `SELECT DISTINCT status FROM cafe_orders` first, then use `LOWER(status) = 'completed'` to handle any capitalisation.
- **Week 11:** Initial reading confused duplicate item lines (same `order_id + line_no + …` row inserted twice by the POS sync) with duplicate orders. The dedup target is the item row, not the order.
- **Week 12:** `status = 'delivered'` (case-sensitive, no trim) silently dropped 8 shipments whose status was `'Delivered'`, `'DELIVERED'`, `' delivered'`, or `'delivered '`; `< week_end` (exclusive) dropped shipments at 23:xx on the last day of the week — again no error, just fewer rows. Fix: run `SELECT DISTINCT status, LENGTH(status) FROM shipments` first; use `LOWER(TRIM(status)) = 'delivered'` and `< week_end + INTERVAL '1 day'`.

### Join on name instead of key

Joining on a text name works when names are unique and stable, but joining on the integer primary key is safer: names can change, collide after a rename, or differ in case.

- **Week 10:** CTEs joined and grouped on `campaign_name` throughout instead of `campaign_id`. Worked because names are unique in this dataset.

### String literal for boolean

Comparing a boolean column to `'false'` (a string) works in Postgres due to implicit casting, but `NOT col` or `col = false` (without quotes) is clearer and avoids accidental string coercion.

- **Week 10:** `WHERE u.is_internal = 'false'` — the idiomatic form is `WHERE NOT u.is_internal`.

### Redundant DISTINCT when a PK column is included

`SELECT DISTINCT` on a set of columns that includes a primary key removes nothing: every row is already unique. The deduplication should target the meaningful grain (e.g. `(user_id, event_name)`), not be applied to a full row that happens to include an ID.

- **Week 10:** `events_full_dedup` applied `DISTINCT` to a column list that included `event_id`. The actual deduplication was done correctly by `MIN(event_ts)` per `(user_id, event_name)` in the next CTE.
- **Week 13:** `SELECT DISTINCT hotel_id, hotel_name, city` on `hotels` (a table whose `hotel_id` is PK) removes nothing and can mask fan-out bugs by hiding unexpected duplicates.

### Redundant joins and casts

Extra joins and unnecessary casts add noise and can mask errors, especially when they are always satisfied or the data is already the right type.

- **Week 11:** `orders_f` did a `LEFT JOIN cafe_stores` to fetch `store_name` and `city`, then carried those columns through two more CTEs before the grid join in `store_daily` already joined `store_days` (which came from `cafe_stores`) directly. The store columns could have come from the grid CTE alone. Additionally, `report_date DATE` is already a `DATE`, so `CAST(r.report_date AS DATE)` in `store_days` is a no-op, and `COUNT(DISTINCT o.order_id)` in `store_daily` is equivalent to `COUNT(o.order_id)` because the join is already at order grain (one row per order per day after the `LEFT JOIN`).
- **Week 12:** `CAST(w.week_start AS DATE)` and `CAST(w.week_end AS DATE)` in `depot_week_spine` are no-ops (both columns are already `DATE`); `COUNT(DISTINCT s.shipment_id)` in `shipments_agg` is equivalent to `COUNT(s.shipment_id)` because the LEFT JOIN is already at shipment grain; `week_no` is selected in `depot_week_spine` and carried through `shipments_agg` but never appears in the final output.
- **Week 13:** `LEFT JOIN hotels` inside `bookings_full_info` to fetch `hotel_name` and `city` is unnecessary; `hotel_month_grid` (built directly from `hotels`) already carries those columns and they are joined in the final `LEFT JOIN`.
- **Week 14:** Redundant join: `customer_channels` joined `shop_channels` for `channel_name`, which was never used downstream (the grid CTE already carried `channel_name` from `shop_channels`).
- **Week 15:** When two streaks share the longest length, the tie-break was `streak_end DESC`, which picked the later streak. The brief asks for the earlier start, so use `streak_start ASC` after `streak_length DESC`.


## Syntax

Official scorecards started in week 6 (5 slips in week 6, 6 in week 7, 6 in week 8). Earlier weeks list slips from the reviews, without an official total.

### Missing or extra commas, and CTE commas

- **Week 2:** Most errors were comma rules in a `WITH` chain (commas between CTEs, none before the final `SELECT`, a stray `SELECT` mid-chain).
- **Week 3:** A missing comma between `order_id` and `SUM(amount)`, later an extra comma.
- **Week 4:** A missing comma.
- **Week 8:** A double comma (`month,,`) and a missing comma after `refund_pct`.

### `AND` between joins, or a join key compared with itself

- **Week 1:** `AND LEFT JOIN` between two joins.
- **Week 3:** The same `AND` between two `LEFT JOIN`s; also `o.restaurant_id = o.restaurant_id`.
- **Week 5:** Two `ON` clauses in one join (should be one `ON` with `AND`).
- **Week 7:** `ON d.rider_id = d.rider_id`, which blew up to 95 rows.

### `ORDER BY a AND b`, or `ORDER BY` twice

- **Week 4:** This slip was already being asked about.
- **Week 5:** `ORDER BY` with `AND`, or written twice.
- **Week 6:** `ORDER BY month_start AND plan_name` (twice), and `ORDER BY ORDER BY`. Clean in week 7.

### Missing `GROUP BY` after editing a CTE

- **Week 3:** Non-aggregated columns left out of `GROUP BY`.
- **Week 4:** `team_name` selected with aggregates but no `GROUP BY` in an early CTE (hidden behind a typo).
- **Week 6:** Missing `GROUP BY` in the metrics CTE, then again after rewriting it.
- **Week 7:** Missing `GROUP BY` after a CTE edit (third week running).
- **Week 8:** Not forgotten in the FINAL week; it had been a target going in.

### Quotes, reserved words, and names

- **Week 3:** CTE named `full` (reserved); `DISTINCT(r1.restaurants)` used the table name as a column and treated `DISTINCT` like a function.
- **Week 4:** Typo `agent_nam e`; unclosed quote; double quotes around dates; `DD-MM-YYYY` date format. Single quotes are for values, double quotes for names, dates are `'YYYY-MM-DD'`.
- **Week 5:** `"active"` (double quotes); `WITH` repeated before the second CTE.
- **Week 6:** Alias `p` used in a CTE whose `FROM` never defined `p`.
- **Week 7:** `r.report_weeks` (table name as a column); `d.month_start` left over from week 6.
- **Week 8:** `m.report_months` (table name as a column, same pattern as week 7); `month` aliased without `AS` (reserved word).
- **Week 9:** `GROUP BY orders_revenue` used a CTE name as a column; join referenced `order_revenue` while the CTE was named `orders_revenues`; `customer_id` was ambiguous in `PARTITION BY` (needed `o.customer_id`).
- **Week 14:** Referenced `o.line_amount` on `shop_orders` (that column lives on `shop_order_items`; the order-level total is `order_amount`). Syntax scorecard 1, after four clean weeks (10–13).

### Missing the final `SELECT`, and other structure

- **Week 5:** Forgot the final `SELECT` after the CTEs, twice.
- **Week 3 Part 2:** A stray `(` before `COUNT(*)`.
- **Week 4:** Missing table alias (`tickets_metrics` selected as `m`); alias written inside `ROUND()`: `ROUND(AVG(duration) avg_days_to_resolve, 1)`.
- **Week 8:** Extra parenthesis in `ORDER BY (COALESCE(refund_pct, 0) DESC`.

### Dialect mix-ups

- **Week 2:** `DATE_DIFF` (BigQuery). Postgres subtracts dates directly.
- **Week 6:** `COUNTIF` (BigQuery, near miss — switched before running). In Postgres: `COUNT(DISTINCT CASE WHEN … THEN col END)` or `COUNT(*) FILTER (WHERE …)`.
- **Week 7 / 8:** No `COUNTIF` or `ORDER BY … AND` in those weeks.
- **Week 9:** `DATE_TRUNC` left without `::date` again; the truncated timestamp passed through the whole query.
- **Week 13:** `SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END)` is correct but verbose; in Postgres prefer `COUNT(*) FILTER (WHERE status = 'completed')`, or `COUNTIF` in BigQuery.

### Window and `ROUND` typing

- **Week 7:** `LAG()` with no argument.
- **Week 4:** Misplaced `ROUND` closing parenthesis.
- **Weeks 5, 7, 8:** `ROUND` on a float without `::numeric` can bite; it only worked when a side was already numeric.

- **Week 15 extra 1:** `LEFT JOIN cum_customers c` without `ON` caused `syntax error at or near "ORDER"`. Later, `s.sales_day` did not exist; the column is `s.sale_day`. The final alias was `cumulative_sales`, but the brief asked for `running_amount`.
- **Week 15 extra 2:** Used `DATE_DIFF`, which is BigQuery. In PostgreSQL, subtract the two `date` columns. Also joined `ON o.customer_id = o.customer_id`, which duplicated rows. Window ordered by `order_day` only, without `order_id` for same-day ties, and the query had no final `ORDER BY`.
