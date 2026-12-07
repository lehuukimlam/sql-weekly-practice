WITH parcel_sum AS (
    SELECT
        shipment_id,
        COUNT(DISTINCT parcel_id) AS total_parcels
    FROM parcels
    GROUP BY shipment_id
),
depot_week_spine AS (
    SELECT
        d.depot_id,
        d.depot_name,
        d.state,
        w.week_no,
        w.week_label,
        CAST(w.week_start AS DATE) AS week_start,
        CAST(w.week_end AS DATE) AS week_end
    FROM depots d
    CROSS JOIN fiscal_weeks w
),
shipments_agg AS (
    SELECT
        sp.depot_id,
        sp.depot_name,
        sp.state,
        sp.week_no,
        sp.week_label,
        sp.week_start,
        COUNT(DISTINCT s.shipment_id) AS shipments,
        COALESCE(SUM(p.total_parcels), 0) AS parcels,
        CAST(COALESCE(SUM(s.shipping_fee), 0) AS NUMERIC(12, 2)) AS revenue
    FROM depot_week_spine sp
    LEFT JOIN shipments s
        ON s.depot_id = sp.depot_id
       AND LOWER(TRIM(s.status)) = 'delivered'
       AND s.shipped_at >= CAST(sp.week_start AS TIMESTAMP)
       AND s.shipped_at < CAST(sp.week_end AS DATE) + INTERVAL '1 day'
    LEFT JOIN parcel_sum p
        ON s.shipment_id = p.shipment_id
    GROUP BY
        sp.depot_id,
        sp.depot_name,
        sp.state,
        sp.week_no,
        sp.week_label,
        sp.week_start
)
SELECT
    depot_id,
    depot_name,
    state,
    week_label,
    week_start,
    shipments,
    parcels,
    revenue,
    CASE
        WHEN LAG(revenue) OVER (PARTITION BY depot_id ORDER BY week_start) IS NULL
          OR LAG(revenue) OVER (PARTITION BY depot_id ORDER BY week_start) = 0
        THEN NULL
        ELSE ROUND(
            CAST(
                (revenue - LAG(revenue) OVER (PARTITION BY depot_id ORDER BY week_start))
                * 100.0
                / LAG(revenue) OVER (PARTITION BY depot_id ORDER BY week_start)
                AS NUMERIC
            ),
            1
        )
    END AS wow_change_pct
FROM shipments_agg
ORDER BY
    depot_id ASC,
    week_start ASC;
