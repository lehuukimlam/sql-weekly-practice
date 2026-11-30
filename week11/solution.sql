WITH dedup_order_items AS (
    SELECT DISTINCT
        order_id,
        line_no,
        qty,
        unit_price
    FROM cafe_order_items
),
orders_f AS (
    SELECT
        o.order_id,
        o.store_id,
        s.store_name,
        s.city,
        CAST(o.ordered_at AS DATE) AS ordered_day
    FROM cafe_orders o
    LEFT JOIN cafe_stores s
        ON o.store_id = s.store_id
    WHERE o.status IN ('Completed', 'completed')
      AND NOT o.is_test
      AND o.ordered_at >= TIMESTAMP '2026-11-16 00:00:00'
      AND o.ordered_at < TIMESTAMP '2026-11-21 00:00:00'
),
orders_infos AS (
    SELECT
        order_id,
        SUM(qty * unit_price) AS revenue
    FROM dedup_order_items
    GROUP BY order_id
),
orders_full AS (
    SELECT
        o.order_id,
        o.store_id,
        o.store_name,
        o.city,
        o.ordered_day,
        COALESCE(i.revenue, 0) AS revenue
    FROM orders_f o
    LEFT JOIN orders_infos i
        ON o.order_id = i.order_id
),
store_days AS (
    SELECT
        s.store_id,
        s.store_name,
        s.city,
        CAST(r.report_date AS DATE) AS report_date
    FROM cafe_stores s
    CROSS JOIN report_days r
),
store_daily AS (
    SELECT
        sd.store_id,
        sd.store_name,
        sd.city,
        sd.report_date,
        COUNT(DISTINCT o.order_id) AS orders,
        ROUND(CAST(COALESCE(SUM(o.revenue), 0) AS NUMERIC), 2) AS revenue,
        ROUND(
            CAST(
                COALESCE(SUM(o.revenue), 0) / NULLIF(COUNT(DISTINCT o.order_id), 0)
                AS NUMERIC
            ),
            2
        ) AS avg_order_value
    FROM store_days sd
    LEFT JOIN orders_full o
        ON sd.store_id = o.store_id
       AND sd.report_date = o.ordered_day
    GROUP BY
        sd.store_id,
        sd.store_name,
        sd.city,
        sd.report_date
),
store_metrics AS (
    SELECT
        store_id,
        store_name,
        city,
        report_date,
        orders,
        revenue,
        avg_order_value,
        ROUND(
            CAST(
                AVG(revenue) OVER (
                    PARTITION BY store_id
                    ORDER BY report_date
                    ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
                ) AS NUMERIC
            ),
            2
        ) AS rolling_3d_revenue
    FROM store_daily
)
SELECT *
FROM store_metrics
ORDER BY store_id ASC, report_date ASC;
