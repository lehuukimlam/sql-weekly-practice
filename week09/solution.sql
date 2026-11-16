WITH grid AS (
    SELECT 
        m.month_start,
        o.month_offset,
        c.channel_name
    FROM channels c
    CROSS JOIN cohort_months m 
    CROSS JOIN month_offsets o
),

customers_channels AS (
    SELECT 
        c.customer_id,
        c.customer_name,
        ch.channel_name
    FROM customers c 
    LEFT JOIN channels ch 
        ON c.channel_id = ch.channel_id
),

orders_revenues AS (
    SELECT 
        order_id,
        SUM(unit_price * quantity) AS total_rev
    FROM order_items 
    GROUP BY order_id
),

orders_full_info AS (
    SELECT 
        o.order_id,
        o.customer_id, 
        DATE_TRUNC('month', o.ordered_at) AS ordered_at,
        o.status,
        DATE_TRUNC('month', MIN(o.ordered_at) OVER (PARTITION BY o.customer_id)) AS first_order,
        r.total_rev,
        cc.channel_name 
    FROM orders o 
    LEFT JOIN customers_channels cc 
        ON o.customer_id = cc.customer_id
    LEFT JOIN orders_revenues r 
        ON r.order_id = o.order_id
    WHERE o.status = 'completed'
),

-- 1. Tính kích thước cohort (cohort_size) cho từng (cohort_month, channel_name)
base_cohort_sizes AS (
    SELECT 
        first_order AS cohort_month,
        channel_name,
        COUNT(DISTINCT customer_id) AS cohort_size
    FROM orders_full_info
    GROUP BY first_order, channel_name
),

-- 2. Tính số lượng khách active và doanh thu theo từng grid
cohort_activity AS (
    SELECT  
        g.month_start AS cohort_month,
        g.channel_name,
        g.month_offset,
        
        COUNT(DISTINCT CASE 
            WHEN (EXTRACT(YEAR FROM o.ordered_at) - EXTRACT(YEAR FROM g.month_start)) * 12 + 
                 (EXTRACT(MONTH FROM o.ordered_at) - EXTRACT(MONTH FROM g.month_start)) = g.month_offset 
            THEN o.customer_id 
        END) AS active_customers,
        
        SUM(CASE 
            WHEN (EXTRACT(YEAR FROM o.ordered_at) - EXTRACT(YEAR FROM g.month_start)) * 12 + 
                 (EXTRACT(MONTH FROM o.ordered_at) - EXTRACT(MONTH FROM g.month_start)) = g.month_offset 
            THEN o.total_rev 
        END) AS revenue
        
    FROM grid g  
    LEFT JOIN orders_full_info o 
        ON g.channel_name = o.channel_name
        AND g.month_start = o.first_order
    GROUP BY g.month_start, g.channel_name, g.month_offset
),

-- 3. Tính toán các chỉ số cơ bản (cohort_size, active_customers, retention_pct)
base_metrics AS (
    SELECT 
        g.month_start AS cohort_month,
        g.channel_name,
        g.month_offset,
        COALESCE(b.cohort_size, 0) AS cohort_size,
        COALESCE(a.active_customers, 0) AS active_customers,
        COALESCE(a.revenue, 0) AS revenue,
        -- Tránh lỗi chia cho 0 và ép kiểu numeric để phép chia không bị làm tròn thành 0
        CASE 
            WHEN b.cohort_size > 0 THEN ROUND(CAST(a.active_customers AS NUMERIC) / b.cohort_size, 4)
            ELSE NULL 
        END AS retention_pct
    FROM grid g
    LEFT JOIN base_cohort_sizes b 
        ON g.month_start = b.cohort_month 
        AND g.channel_name = b.channel_name
    LEFT JOIN cohort_activity a 
        ON g.month_start = a.cohort_month 
        AND g.channel_name = a.channel_name 
        AND g.month_offset = a.month_offset
)

-- 4. Áp dụng window functions (LAG, DENSE_RANK) ở tầng ngoài cùng
SELECT 
    cohort_month,
    channel_name,
    month_offset,
    cohort_size,
    active_customers,
    revenue,
    retention_pct,
    -- Lấy giá trị retention của tháng trước (offset trước đó) trong cùng 1 cohort & channel
    LAG(retention_pct) OVER (
        PARTITION BY cohort_month, channel_name 
        ORDER BY month_offset
    ) AS prev_retention,
    -- Xếp hạng tỷ lệ retention trong cùng một month_offset (cao nhất đứng trước, giá trị 0.0 đứng trước NULL, NULL đứng cuối)
    DENSE_RANK() OVER (
        PARTITION BY month_offset 
        ORDER BY retention_pct DESC NULLS LAST
    ) AS retention_rank
FROM base_metrics
ORDER BY cohort_month, channel_name, month_offset;
