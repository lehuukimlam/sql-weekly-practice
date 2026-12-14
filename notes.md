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

---

## 5. Join theo khoảng thời gian (date range join)

Join bảng fact với bảng kỳ báo cáo (ví dụ `fiscal_weeks` có `week_start` / `week_end`) bằng cách so sánh trực tiếp timestamp với hai cột ngày: `>= week_start` và `< week_end + INTERVAL '1 day'` (khoảng nửa mở, bắt trọn giờ cuối ngày).

```sql
-- Gắn shipment vào fiscal_week đúng
LEFT JOIN fiscal_weeks w
    ON s.shipped_at >= w.week_start
   AND s.shipped_at <  w.week_end + INTERVAL '1 day'
```

Khi kết hợp với lưới depot × tuần (`CROSS JOIN`), đặt điều kiện khoảng vào `ON` của `LEFT JOIN` chứ không phải `WHERE`:

```sql
FROM depot_week_spine sp
LEFT JOIN shipments s
    ON  s.depot_id  = sp.depot_id
   AND  LOWER(TRIM(s.status)) = 'delivered'
   AND  s.shipped_at >= sp.week_start
   AND  s.shipped_at <  sp.week_end + INTERVAL '1 day'
```

**Lưu ý:**

**(a) `week_end` là ngày (DATE), `shipped_at` là timestamp — dễ mất dòng cuối ngày.** `<= week_end` hoặc `< week_end` ép timestamp so với `DATE` và bỏ qua mọi timestamp sau `YYYY-MM-DD 00:00:00` trong ngày đó (ví dụ 23:15, 23:59). Luôn dùng `< week_end + INTERVAL '1 day'` để có khoảng nửa mở.

**(b) Không dùng `BETWEEN` với timestamp.** `BETWEEN week_start AND week_end` ngầm là `<= week_end`, tức là inclusive theo kiểu DATE nhưng vẫn bỏ hàng có timestamp trong ngày cuối.

**(c) Đọc đề xem `week_end` có "tính trọn ngày" không.** Nếu đề nói inclusive thì phải dùng `< week_end + INTERVAL '1 day'`; nếu đề nói exclusive thì `< week_end` là đúng.

**(d) Dùng bảng kỳ có sẵn, không hardcode ngày.** `JOIN fiscal_weeks` hoặc `JOIN report_days` linh hoạt hơn `WHERE shipped_at >= '2026-11-04' AND shipped_at < '2026-12-02'`.

Xem ví dụ thực tế: `week12/solution.sql`.

---

## 6. Chuẩn hoá giá trị text trước khi lọc (LOWER/TRIM)

Trước khi lọc theo cột text có nguồn gốc không đồng nhất (nhiều hệ thống, nhập tay, v.v.), áp `LOWER(TRIM(col))` để loại bỏ khoảng trắng đầu/cuối và chuẩn về chữ thường.

```sql
WHERE LOWER(TRIM(s.status)) = 'delivered'
-- hoặc trong ON của LEFT JOIN:
AND LOWER(TRIM(s.status)) = 'delivered'
```

Trước khi viết điều kiện lọc, kiểm tra giá trị thực trong bảng:

```sql
SELECT DISTINCT status, LENGTH(status) AS len
FROM shipments
ORDER BY status;
```

**Lưu ý:**

**(a) `= 'delivered'` thất bại thầm lặng.** Các giá trị `'Delivered'`, `'DELIVERED'`, `' delivered'`, `'delivered '` đều không khớp — không có lỗi, chỉ mất dòng; rất khó phát hiện nếu không kiểm tra `DISTINCT`.

**(b) `IN ('delivered', 'Delivered', ...)` dễ thiếu biến thể.** Liệt kê không bao giờ đầy đủ nếu không biết trước tất cả giá trị; `LOWER(TRIM())` xử lý mọi biến thể trong một lần.

**(c) `TRIM` chỉ xử lý đầu và cuối.** Khoảng trắng ở giữa (`'deli vered'`) không bị xoá; `LOWER` không ảnh hưởng chữ số hay ký tự đặc biệt.

**(d) Đặt điều kiện trong `ON` khi lọc vế phải của `LEFT JOIN`.** Nếu dùng `WHERE LOWER(TRIM(s.status)) = 'delivered'` sau `LEFT JOIN`, các dòng không khớp (NULL từ shipments) bị loại — join trở thành INNER JOIN. Đặt vào `ON` giữ đủ lưới.

Xem ví dụ thực tế: `week12/solution.sql`.

---

## 7. Lưới đầy đủ bằng CROSS JOIN (dimension × period grid)

Khi đề bài yêu cầu **mọi thực thể phải xuất hiện ở mọi kỳ** dù không có hoạt động nào (ví dụ: "mọi khách sạn phải xuất hiện ở cả 2 tháng", giá trị bằng 0 chứ không phải NULL), cần dựng lưới đầy đủ trước rồi mới join dữ liệu thực tế vào.

**Bước 1 — Dựng lưới** (`CROSS JOIN` hai bảng dimension và period):

```sql
hotel_month_grid AS (
    SELECT
        h.hotel_id,
        h.hotel_name,
        h.city,
        m.month_label
    FROM hotels h
    CROSS JOIN hotel_report_months m
)
```

**Bước 2 — Tổng hợp dữ liệu thực tế về đúng grain** (`hotel_id, month_label`) trong một CTE riêng:

```sql
hotel_metrics AS (
    SELECT
        hotel_id,
        month_label,
        SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed_bookings,
        ROUND(SUM(CASE WHEN status = 'completed' THEN total_amount ELSE 0 END), 2) AS revenue
    FROM bookings_full_info   -- đã lọc status, date range
    GROUP BY hotel_id, month_label
)
```

**Bước 3 — LEFT JOIN lưới với metrics theo cả hai khoá:**

```sql
hotel_month_base AS (
    SELECT
        g.hotel_id,
        g.hotel_name,
        g.city,
        g.month_label,
        COALESCE(m.completed_bookings, 0) AS completed_bookings,
        COALESCE(m.revenue, 0.00)         AS revenue   -- Bước 4: COALESCE về 0
    FROM hotel_month_grid g
    LEFT JOIN hotel_metrics m
        ON  m.hotel_id    = g.hotel_id
        AND m.month_label = g.month_label
)
```

**Bước 5 — Áp window function SAU KHI đã có số 0:**

```sql
SELECT
    ...,
    DENSE_RANK() OVER (PARTITION BY city, month_label ORDER BY revenue DESC) AS city_revenue_rank,
    ROUND(
        revenue * 100.0 / NULLIF(SUM(revenue) OVER (PARTITION BY city, month_label), 0),
        1
    ) AS city_revenue_share_pct
FROM hotel_month_base
```

**Phương án thay thế:** LEFT JOIN lưới thẳng vào bảng fact (không qua CTE metrics), đặt toàn bộ điều kiện lọc (`status`, date range) trong `ON`, rồi `GROUP BY` các cột lưới. Lúc này dùng `COUNT(b.booking_id)` thay vì `COUNT(*)` để không đếm dòng NULL:

```sql
FROM hotel_month_grid g
LEFT JOIN hotel_bookings b
    ON  b.hotel_id = g.hotel_id
    AND LOWER(TRIM(b.status)) = 'completed'
    AND b.check_in_at >= g.month_start
    AND b.check_in_at <  g.month_end + INTERVAL '1 day'
GROUP BY g.hotel_id, g.hotel_name, g.city, g.month_label
```

**Lưu ý:**

**(a) Kiểm tra số dòng = số thực thể × số kỳ.** Với 7 khách sạn × 2 tháng → 14 dòng; nếu ra ít hơn thì lưới bị thiếu hoặc điều kiện lọc đặt sai chỗ.

**(b) Điều kiện lọc phải nằm trong `ON`, không phải `WHERE`.** `WHERE b.status = 'completed'` sau `LEFT JOIN` loại bỏ các dòng NULL (hàng không có booking) và biến join thành INNER JOIN.

**(c) Lấy kỳ từ bảng có sẵn, không hardcode ngày.** `CROSS JOIN hotel_report_months` linh hoạt hơn `WHERE month_label IN ('2026-11', '2026-12')`.

**(d) Không cần `DISTINCT` khi cả hai bảng có PK.** `CROSS JOIN` trên hai bảng có primary key đã tạo lưới duy nhất.

**(e) Join theo id, không theo tên.** Hai khách sạn có thể cùng tên (ví dụ 2 "Harbour View"); join theo `hotel_id` tránh gộp nhầm.

**(f) `COALESCE` trước khi dùng window function.** `LAG`, `AVG() OVER`, `SUM() OVER`, `DENSE_RANK()` sẽ thấy NULL thay vì 0 nếu chưa `COALESCE`; kết quả tính sai.

Xem ví dụ thực tế: `week13/solution.sql`.
