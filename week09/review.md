# Week 9 review

**Date:** 2026-11-16 (Australia/Sydney).

**Level:** 51 → 53/100.

**Result:** `cohort_size`, `active_customers`, `prev_retention` and `retention_rank` matched all 27 rows. The misses were in output shape: `revenue` showed 0 instead of `NULL`, `retention_pct` was a fraction instead of a percentage, `activity_month` was missing, `cohort_month` was a date instead of `YYYY-MM` text, and the final `ORDER BY` was wrong.

## What went well

- `DENSE_RANK … ORDER BY retention_pct DESC NULLS LAST` on the first try, so a real 0.0 ranks ahead of `NULL`. This fixes the NULLs-first-under-`DESC` habit from weeks 4–8.
- The channel × cohort month × offset grid was built with `CROSS JOIN`.
- `status = 'completed'` was filtered before finding each customer's first order, so cancelled orders don't create cohorts (Ivy) or shift them (Ken).
- `order_items` was pre-aggregated per order, so there is no fan-out. `quantity` was added to revenue in session.
- `retention_pct` is `NULL` when `cohort_size` is 0, as the brief asks.

## Logic misses

1. **`COALESCE(a.revenue, 0)`.** The brief says revenue is `NULL` when there are no completed orders. The draft before FINAL had it right. This is the same force-to-0 habit as week 8.
2. **`retention_pct` is a 0–1 fraction rounded to 4 decimals** (`1.0000`). It should be a percentage rounded to 1 decimal: `ROUND(active_customers * 100.0 / NULLIF(cohort_size, 0), 1)`. The rank still matched because the order is the same.
3. **Output shape.** `activity_month` is missing, and `cohort_month` should be `TO_CHAR(..., 'YYYY-MM')`.
4. **`ORDER BY`.** The brief asks for `cohort_month, month_offset, retention_rank, channel_name`. The FINAL sorted by `cohort_month, channel_name, month_offset`.
5. **Style.** The `EXTRACT(YEAR)*12 + EXTRACT(MONTH)` offset arithmetic works but is long. `(month_start + month_offset * INTERVAL '1 month')::date AS activity_month` in the grid is shorter and also gives the missing column. `DATE_TRUNC` was again left without `::date`.

## Syntax scorecard (3 slips)

1. `customer_id` was ambiguous in `PARTITION BY` (it needed `o.`).
2. `GROUP BY orders_revenue`, which used a CTE name as a column (same family as `m.report_months`).
3. The join referenced `order_revenue`, but the CTE was named `orders_revenues`.

There were no missing `GROUP BY`, comma, or parenthesis slips this week.

## Tóm tắt

Khớp `cohort_size`, `active_customers`, `prev_retention` và `retention_rank` ở cả 27 dòng, và đã dùng `NULLS LAST` ngay từ đầu. Các lỗi còn lại: revenue bị `COALESCE` thành 0 (lại là thói quen ép về 0), retention chưa nhân 100 và chưa làm tròn 1 chữ số, thiếu cột `activity_month`, tháng chưa ở dạng `YYYY-MM`, và sai `ORDER BY`. Level 51 → 53. Scorecard có 3 lỗi syntax.
