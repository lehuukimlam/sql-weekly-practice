# Ghi chú pattern SQL

Các pattern hay dùng, ghi lại để nhớ.

---

## 1. Cohort: gắn user với tháng đầu tiên mua hàng

Bắt đầu từ bảng `orders`, tìm đơn hợp lệ sớm nhất của từng user, rồi tính `month_offset` là số tháng từ `cohort_month` đến tháng hoạt động. Đếm `COUNT(DISTINCT customer_id)` trên lưới `cohort_month × month_offset`.

```sql
-- Bước 1: gán cohort_month cho mỗi user
WITH first_orders AS (
    SELECT
        customer_id,
        DATE_TRUNC('month', MIN(ordered_at))::date AS cohort_month
    FROM orders
    WHERE status = 'completed'
    GROUP BY customer_id
),

-- Bước 2: đếm user hoạt động tại mỗi (cohort_month, month_offset)
retention AS (
    SELECT
        fo.cohort_month,
        (DATE_PART('year', AGE(DATE_TRUNC('month', o.ordered_at), fo.cohort_month)) * 12
         + DATE_PART('month', AGE(DATE_TRUNC('month', o.ordered_at), fo.cohort_month)))::int
            AS month_offset,
        COUNT(DISTINCT o.customer_id) AS active_customers
    FROM first_orders fo
    JOIN orders o USING (customer_id)
    WHERE o.status = 'completed'
    GROUP BY fo.cohort_month, month_offset
)
SELECT * FROM retention ORDER BY cohort_month, month_offset;
```

---

## 2. Funnel theo thứ tự chặt (signup → trial_start → paid …)

**Bước 1 — CTE lấy thời điểm đầu tiên của mỗi hành động (tự dedup bằng MIN):**

```sql
user_stage_times AS (
    SELECT
        user_id,
        MIN(CASE WHEN event_name = 'visit'       THEN event_ts END) AS first_visit_ts,
        MIN(CASE WHEN event_name = 'signup'      THEN event_ts END) AS first_signup_ts,
        MIN(CASE WHEN event_name = 'trial_start' THEN event_ts END) AS first_trial_ts,
        MIN(CASE WHEN event_name = 'paid'        THEN event_ts END) AS first_paid_ts
    FROM events
    GROUP BY user_id
)
```

**Bước 2 — CTE áp rule thứ tự, đếm từng bước:**

```sql
funnel_counts AS (
    SELECT
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                 THEN 1 ELSE 0 END)                                             AS visitors,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                 THEN 1 ELSE 0 END)                                             AS signups,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                  AND first_trial_ts  >= first_signup_ts
                 THEN 1 ELSE 0 END)                                             AS trials,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                  AND first_trial_ts  >= first_signup_ts
                  AND first_paid_ts   >= first_trial_ts
                 THEN 1 ELSE 0 END)                                             AS paid
    FROM user_stage_times
)
```

Mỗi điều kiện thêm vào đảm bảo funnel chặt: user bị loại khỏi bước sau nếu thứ tự thời gian sai.

---

## 3. Tỷ trọng trên cả cột (% của tổng)

`OVER ()` không có `PARTITION BY` → tính tổng toàn bộ cột, không cần `GROUP BY` hay subquery riêng.

```sql
SELECT
    campaign_name,
    paid,
    ROUND(
        paid * 100.0 / NULLIF(SUM(paid) OVER (), 0),
        1
    ) AS paid_share_pct
FROM campaign_funnel
ORDER BY paid DESC;
```

`NULLIF(..., 0)` tránh chia-cho-0: trả về `NULL` thay vì lỗi khi tổng bằng 0.
