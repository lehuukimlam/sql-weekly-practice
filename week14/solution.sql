WITH customer_channels AS (
    SELECT
        c.customer_id,
        c.channel_id,
        ch.channel_name
    FROM shop_customers c
    LEFT JOIN shop_channels ch
        ON c.channel_id = ch.channel_id
),
orders_qty AS (
    SELECT
        order_id,
        SUM(qty) AS total_qty
    FROM shop_order_items
    GROUP BY order_id
),
grid AS (
    SELECT
        c.channel_id,
        c.channel_name,
        m.month_label
    FROM shop_channels c
    CROSS JOIN shop_report_months m
),
orders_full_info AS (
    SELECT
        o.order_id,
        o.customer_id,
        DATE_TRUNC('month', o.ordered_at) AS ordered_month,
        TO_CHAR(DATE_TRUNC('month', o.ordered_at), 'YYYY-MM') AS month_label,
        TRIM(LOWER(o.status)) AS status,
        DATE_TRUNC('month', MIN(o.ordered_at) OVER (PARTITION BY o.customer_id)) AS first_order_month,
        c.channel_id,
        c.channel_name,
        q.total_qty,
        o.order_amount
    FROM shop_orders o
    LEFT JOIN customer_channels c
        ON c.customer_id = o.customer_id
    LEFT JOIN orders_qty q
        ON q.order_id = o.order_id
    WHERE TRIM(LOWER(o.status)) = 'completed'
),
channel_metrics AS (
    SELECT
        g.channel_id,
        g.channel_name,
        g.month_label,
        COUNT(DISTINCT CASE
            WHEN o.first_order_month = o.ordered_month THEN o.customer_id
        END) AS new_customers,
        COUNT(DISTINCT CASE
            WHEN o.ordered_month > o.first_order_month THEN o.customer_id
        END) AS returning_customers,
        COALESCE(COUNT(DISTINCT o.order_id), 0) AS completed_orders,
        COALESCE(SUM(o.total_qty), 0) AS units_sold,
        COALESCE(SUM(o.order_amount), 0) AS revenue
    FROM grid g
    LEFT JOIN orders_full_info o
        ON o.channel_id = g.channel_id
       AND o.month_label = g.month_label
    GROUP BY
        g.channel_id,
        g.channel_name,
        g.month_label
)
SELECT
    channel_id,
    channel_name,
    month_label,
    new_customers,
    returning_customers,
    completed_orders,
    units_sold,
    revenue,
    ROUND(
        returning_customers * 100.0
        / NULLIF(new_customers + returning_customers, 0),
        1
    ) AS returning_share_pct,
    DENSE_RANK() OVER (
        PARTITION BY month_label
        ORDER BY revenue DESC
    ) AS revenue_rank
FROM channel_metrics
ORDER BY
    month_label,
    revenue_rank,
    channel_id ASC;
