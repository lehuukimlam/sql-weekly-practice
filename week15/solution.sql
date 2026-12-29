WITH streak_full_infos AS (
    SELECT
        s.customer_id,
        n.customer_name,
        s.week_no
    FROM streak_active_weeks s
    LEFT JOIN streak_customers n
        ON s.customer_id = n.customer_id
    WHERE s.week_no IS NOT NULL
),
streak_infos AS (
    SELECT
        customer_id,
        customer_name,
        week_no,
        CASE
            WHEN LAG(week_no) OVER (PARTITION BY customer_id ORDER BY week_no) IS NULL
              OR week_no - LAG(week_no) OVER (PARTITION BY customer_id ORDER BY week_no) <> 1
            THEN 1
            ELSE 0
        END AS is_new_streak
    FROM streak_full_infos
),
streak_infos_2 AS (
    SELECT
        customer_id,
        customer_name,
        week_no,
        is_new_streak,
        SUM(is_new_streak) OVER (PARTITION BY customer_id ORDER BY week_no) AS streak_tag
    FROM streak_infos
),
streak_lengths AS (
    SELECT
        customer_id,
        customer_name,
        streak_tag,
        COUNT(*) AS streak_length,
        MIN(week_no) AS streak_start,
        MAX(week_no) AS streak_end
    FROM streak_infos_2
    GROUP BY
        customer_id,
        customer_name,
        streak_tag
),
ranked_streaks AS (
    SELECT
        customer_id,
        customer_name,
        streak_length AS longest_streak,
        streak_start,
        streak_end,
        ROW_NUMBER() OVER (
            PARTITION BY customer_id
            ORDER BY streak_length DESC, streak_end DESC
        ) AS rn
    FROM streak_lengths
)
SELECT
    c.customer_id,
    c.customer_name,
    COALESCE(r.longest_streak, 0) AS longest_streak,
    r.streak_start,
    r.streak_end
FROM streak_customers c
LEFT JOIN ranked_streaks r
    ON c.customer_id = r.customer_id
   AND r.rn = 1
ORDER BY c.customer_id;
