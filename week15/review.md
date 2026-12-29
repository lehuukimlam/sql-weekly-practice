# Week 15 review: longest consecutive active-week streak

**Result:** 4/5 rows correct. Dung (customer 4) has two streaks of length 2: weeks 1–2 and weeks 4–5. The brief says that when the longest length is tied, take the streak that starts earlier, so the expected row is start 1, end 2. The final query orders ties by `streak_end DESC`, so it returns start 4, end 5. Level 64 → 64. Syntax scorecard: 0.

Lam asked for conceptual hints while learning how to label streaks (`LAG` to mark a new streak, then a running `SUM` of that flag). The submitted query uses that pattern correctly.

**Done well**
- `LAG(week_no)` within each customer marks a new streak when the previous active week is missing or not exactly 1 earlier.
- Running `SUM(is_new_streak) OVER (PARTITION BY customer_id ORDER BY week_no)` gives a stable `streak_tag` per consecutive group.
- Grouping by `customer_id` and `streak_tag` gets streak length, `MIN(week_no)` as start, and `MAX(week_no)` as end.
- `ROW_NUMBER()` keeps one streak per customer; `LEFT JOIN` from `streak_customers` keeps Em with `longest_streak = 0` and NULL start/end.

**Logic to improve**
- Tie-break must follow the brief: after `streak_length DESC`, use `streak_start ASC`, not `streak_end DESC`. A later end is not the same as an earlier start when two streaks have the same length.
- `WHERE s.week_no IS NOT NULL` does nothing here: `week_no` is part of the primary key of `streak_active_weeks`.
