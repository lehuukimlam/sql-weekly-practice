# SQL weekly practice

Weekly Postgres analytics SQL practice for Australian data analyst / BI interview prep.

Each `weekNN/` folder holds that week's question, the setup script that loads the sample tables, the FINAL query as submitted, and the review from that session (level, syntax slips, logic misses).

Queries in `solution.sql` are the submitted FINAL answers, including mistakes. They are not model solutions.

## How to run

Create a local Postgres database, then load a week's tables and run the submitted query:

```bash
createdb practice   # once
psql -d practice -f week09/setup.sql
psql -d practice -f week09/solution.sql
```

Replace `week09` with the week you want. Week 1 has no `setup.sql`: that brief had no sample database.

## Progress

Dates are in Australia/Sydney. Levels are on a 1–100 practice scale from these sessions, not a formal exam score. Syntax-slip counts are official scorecard totals from week 6 onward; earlier weeks are `n/a` when slips were listed but not tallied.

| Week | Date | Topic / scenario | Level /100 | Syntax slips | Main logic lessons |
| --- | --- | --- | --- | --- | --- |
| 1 | 2026-09-22 | City completed-order AOV (joins + aggregation) | n/a | n/a | Order grain before city averages: join to `order_items` multiplies rows; `SUM` to one row per order first |
| 2 | 2026-09-28 | Customer order patterns (`ROW_NUMBER` / `LAG`) | 35 | n/a | Window `PARTITION BY` customer; cover every required column and put `ORDER BY` in the outer query |
| 3 | 2026-10-06 | Cuisine revenue / refund scorecard + `LEFT JOIN` debug | 38 | n/a | Pre-aggregate items and refunds per order to avoid fan-out; `LEFT JOIN` + `WHERE` on the right table acts like an inner join; `COUNT(*)` vs `COUNT(col)` after a `LEFT JOIN` |
| 4 | 2026-10-12 | Support-desk team scorecard | 41 | n/a | Keep every team (including zeros); put ticket filters in `ON`; `COUNT(ticket_id)` not `COUNT(DISTINCT resolved_at)`; match column names and sort direction to the brief |
| 5 | 2026-10-19 | Course enrolments report with `RANK` | 43 | n/a | `COUNT(DISTINCT student_id)`; rank the column the brief asks for; `COALESCE` must sit inside `RANK` / `ORDER BY … DESC` (NULLs sort first); join on keys, not names |
| 6 | 2026-10-27 | Gym plan × month revenue scorecard (`LAG`, `DENSE_RANK`) | 46 | 5 | For “every X in every Y”, `CROSS JOIN` the dimensions then `LEFT JOIN` facts; don’t hardcode an open-ended date filter; match output names and types |
| 7 | 2026-11-02 | City × week rider performance (grid, tips, `DENSE_RANK`) | 49 | 6 | Build the grid on purpose; pre-aggregate tips; `LAG` ordered by time; watch NULLs under `DESC` and exact column order |
| 8 | 2026-11-11 | SaaS region × month billing scorecard | 51 | 6 | Don’t `COALESCE` a missing month’s net to 0 (it should stay `NULL`); don’t turn a real 0% into `NULL`; prefer `NULLS LAST` (or rank on the raw nullable rate) over `COALESCE` inside the rank |
| 9 | 2026-11-16 | Cohort retention by channel (cohort month × offset, LAG, DENSE_RANK NULLS LAST) | 53 | 3 | Keep revenue NULL when there are no orders (don’t COALESCE to 0); percentages ×100 rounded to 1 dp; include every output column (activity_month) and the exact ORDER BY |
| 10 | 2026-11-24 | Funnel by campaign with strict step order (visit → signup → trial_start → paid) | 56 | 0 | DISTINCT on a PK column removes nothing; join on id not name; LEFT JOIN + IS NOT NULL filter = INNER JOIN; boolean compared to string literal |
| 11 | 2026-11-30 | Coffee chain daily revenue + rolling 3-day average (CROSS JOIN grid, dedup lines, window frame ROWS BETWEEN) | 59 | 0 | Use `LOWER(status)` not IN literals; join `report_days` not hardcode dates; `DISTINCT` dedup must include all columns; avoid redundant joins and casts; dedup item lines ≠ dedup orders |
| 12 | 2026-12-07 | Logistics depot × fiscal week report (CROSS JOIN grid, parcel fan-out, LOWER/TRIM status, inclusive week_end, LAG WoW %) | 61 | 0 | `LOWER(TRIM(status))` for case- and space-mixed values; `< week_end + INTERVAL '1 day'` to include end-of-day timestamps; pre-aggregate parcels to shipment grain before joining; compute prev_rev in a CTE instead of repeating LAG four times in CASE |
| 13 | 2026-12-14 | Hotel × month report (duplicate names, conditional aggregation, city share SUM OVER, NULLIF, DENSE_RANK) | 63 | 0 | group by `hotel_id` when names can repeat; `LOWER(TRIM(status))` and `< month_end + INTERVAL '1 day'` catch edge timestamps; pre-aggregate rooms before joining; `NULLIF` on window `SUM` for city revenue share; `DENSE_RANK` for no-gap ranking |
| 14 | 2026-12-24 | Online shop new vs returning customers by acquisition channel × month (grid, first completed order, items fan-out, DENSE_RANK) | 64 | 1 | Filter cancelled orders before the first-order window; pre-aggregate items per order; ROUND(revenue, 2) so zero revenue shows 0.00 |
| 15 | 2026-12-29 | Longest consecutive active-week streak (small drill: LAG new-streak flag, running SUM streak id) | 64 | 0 | Group consecutive weeks by marking a new streak with LAG, then a running SUM of that flag; when longest streaks tie, order by streak_start ASC, not streak_end DESC |

Week 15 extra 1 (2026-12-30): small running-total drill in `week15/extra1/`. Level stays 64. Syntax slips 2. Last column aliased `cumulative_sales` instead of `running_amount`.

Week 15 extra 2 (2026-12-31): small LEAD drill in `week15/extra2/`. Level stays 64. Syntax slips 1. Named window `WINDOW w AS (PARTITION BY o.customer_id ORDER BY o.order_day)`.

Week 5’s FINAL review was 41 → 42; after post-review fixes to `COUNT(DISTINCT)` and the rank expression, the level moved to 43. The progress table uses the end-of-week level.

Week 1 had no separate numeric level. 35/100 was first given after weeks 1–2 together.

## Pattern notes

Short SQL pattern notes (in Vietnamese) for recurring techniques: [`notes.md`](notes.md).
