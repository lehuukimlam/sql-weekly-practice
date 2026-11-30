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

---

## 4. Rolling window (trung bình / tổng trượt)

Muốn tính trung bình hay tổng trượt theo N kỳ thì dùng `AVG` / `SUM` với frame `ROWS BETWEEN N-1 PRECEDING AND CURRENT ROW`, `PARTITION BY` theo thực thể, `ORDER BY` theo ngày.

```sql
AVG(value) OVER (PARTITION BY id ORDER BY date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3d_avg,
SUM(value) OVER (PARTITION BY id ORDER BY date ROWS BETWEEN 2 PRECEDING AND CURRENT ROW) AS rolling_3d_sum
```

**Lưu ý:**

**(a) Lưới ngày đầy đủ là bắt buộc.** Nếu ngày nào không có dữ liệu thì dòng đó không tồn tại trong bảng, và `ROWS` sẽ nhảy sang dòng liền kề trong kết quả — tức là có thể lấy nhầm ngày cách nhau 2–3 ngày thay vì 2–3 kỳ liên tiếp. Cách xử lý: `CROSS JOIN` bảng thực thể với bảng ngày để tạo đủ dòng, rồi `COALESCE` giá trị về `0` **trước** khi chạy window function.

```sql
-- Dựng lưới rồi COALESCE trước, sau đó mới dùng window
store_daily AS (
    SELECT
        sd.store_id,
        sd.report_date,
        COALESCE(SUM(o.revenue), 0) AS revenue   -- 0 cho ngày không có đơn
    FROM (SELECT store_id FROM cafe_stores CROSS JOIN report_days) sd
    LEFT JOIN orders_full o
        ON sd.store_id = o.store_id AND sd.report_date = o.ordered_day
    GROUP BY sd.store_id, sd.report_date
),
store_metrics AS (
    SELECT
        store_id,
        report_date,
        revenue,
        ROUND(
            AVG(revenue) OVER (
                PARTITION BY store_id
                ORDER BY report_date
                ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
            )::numeric, 2
        ) AS rolling_3d_avg
    FROM store_daily
)
```

**(b) Các dòng đầu kỳ tự động tính trên ít dòng hơn.** Dòng đầu tiên chỉ có 1 dòng, dòng thứ hai có 2 dòng — PostgreSQL xử lý đúng mà không cần can thiệp thêm.

**(c) `ROWS` đếm số dòng vật lý, khác `RANGE`.** `RANGE` gom tất cả dòng có cùng giá trị `ORDER BY` vào cùng một bucket; `ROWS` đếm chính xác N dòng. Với dữ liệu chuỗi thời gian không có ngày trùng, cả hai cho kết quả như nhau, nhưng `ROWS` rõ ràng hơn về ý định.

Xem ví dụ thực tế: `week11/solution.sql`.
