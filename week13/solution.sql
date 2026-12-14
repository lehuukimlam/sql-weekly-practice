WITH hotel_rev AS (
    SELECT
        booking_id,
        COUNT(*) AS total_room
    FROM hotel_booking_rooms
    GROUP BY booking_id
),
bookings_full_info AS (
    SELECT
        b.booking_id,
        b.hotel_id,
        m.month_label,
        LOWER(TRIM(b.status)) AS status,
        b.total_amount,
        h.hotel_name,
        h.city,
        COALESCE(r.total_room, 0) AS total_room
    FROM hotel_bookings b
    LEFT JOIN hotels h
        ON h.hotel_id = b.hotel_id
    LEFT JOIN hotel_rev r
        ON r.booking_id = b.booking_id
    INNER JOIN hotel_report_months m
        ON b.check_in_at >= m.month_start
       AND b.check_in_at < m.month_end + INTERVAL '1 day'
),
distinct_hotels AS (
    SELECT DISTINCT
        hotel_id,
        hotel_name,
        city
    FROM hotels
),
report_months AS (
    SELECT DISTINCT
        month_label
    FROM hotel_report_months
),
hotel_month_grid AS (
    SELECT
        dh.hotel_id,
        dh.hotel_name,
        dh.city,
        rm.month_label
    FROM distinct_hotels dh
    CROSS JOIN report_months rm
),
hotel_metrics_1 AS (
    SELECT
        hotel_id,
        hotel_name,
        city,
        month_label,
        SUM(CASE WHEN status = 'completed' THEN 1 ELSE 0 END) AS completed_bookings,
        SUM(CASE WHEN status = 'cancelled' THEN 1 ELSE 0 END) AS cancelled_bookings,
        SUM(CASE WHEN status = 'completed' THEN total_room ELSE 0 END) AS rooms_sold,
        ROUND(SUM(CASE WHEN status = 'completed' THEN total_amount ELSE 0 END), 2) AS revenue
    FROM bookings_full_info
    GROUP BY
        hotel_id,
        hotel_name,
        city,
        month_label
),
hotel_month_base AS (
    SELECT
        g.hotel_id,
        g.hotel_name,
        g.city,
        g.month_label,
        COALESCE(hm.completed_bookings, 0) AS completed_bookings,
        COALESCE(hm.cancelled_bookings, 0) AS cancelled_bookings,
        COALESCE(hm.rooms_sold, 0) AS rooms_sold,
        COALESCE(hm.revenue, 0.00) AS revenue
    FROM hotel_month_grid g
    LEFT JOIN hotel_metrics_1 hm
        ON hm.hotel_id = g.hotel_id
       AND hm.month_label = g.month_label
)
SELECT
    hotel_id,
    hotel_name,
    city,
    month_label,
    completed_bookings,
    cancelled_bookings,
    rooms_sold,
    revenue,
    ROUND(
        (cancelled_bookings * 100.0) / NULLIF(completed_bookings + cancelled_bookings, 0),
        1
    ) AS cancellation_rate_pct,
    ROUND(
        (revenue * 100.0) / NULLIF(SUM(revenue) OVER (PARTITION BY city, month_label), 0),
        1
    ) AS city_revenue_share_pct,
    DENSE_RANK() OVER (
        PARTITION BY city, month_label
        ORDER BY revenue DESC
    ) AS city_revenue_rank
FROM hotel_month_base
ORDER BY
    month_label ASC,
    city ASC,
    city_revenue_rank ASC,
    hotel_id ASC;
