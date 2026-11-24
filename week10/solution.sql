WITH user_camp AS (
    SELECT DISTINCT
        u.user_id,
        c.campaign_name
    FROM users u
    LEFT JOIN campaigns c
        ON u.campaign_id = c.campaign_id
    WHERE u.is_internal = 'false'
),
events_full AS (
    SELECT
        e.event_id,
        e.user_id,
        e.event_name,
        e.event_ts,
        c.campaign_name
    FROM events e
    LEFT JOIN user_camp c
        ON e.user_id = c.user_id
),
events_full_dedup AS (
    SELECT DISTINCT
        event_id,
        user_id,
        event_name,
        event_ts,
        campaign_name
    FROM events_full
),
user_stage_times AS (
    SELECT
        campaign_name,
        user_id,
        MIN(CASE WHEN event_name = 'visit'       THEN event_ts END) AS first_visit_ts,
        MIN(CASE WHEN event_name = 'signup'      THEN event_ts END) AS first_signup_ts,
        MIN(CASE WHEN event_name = 'trial_start' THEN event_ts END) AS first_trial_ts,
        MIN(CASE WHEN event_name = 'paid'        THEN event_ts END) AS first_paid_ts
    FROM events_full_dedup
    WHERE campaign_name IS NOT NULL
    GROUP BY campaign_name, user_id
),

events_metrics AS (
    SELECT
        campaign_name,
        SUM(CASE WHEN first_visit_ts IS NOT NULL THEN 1 ELSE 0 END) AS visitors,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                 THEN 1 ELSE 0 END) AS signups,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                  AND first_trial_ts  >= first_signup_ts
                 THEN 1 ELSE 0 END) AS trials,
        SUM(CASE WHEN first_visit_ts IS NOT NULL
                  AND first_signup_ts >= first_visit_ts
                  AND first_trial_ts  >= first_signup_ts
                  AND first_paid_ts   >= first_trial_ts
                 THEN 1 ELSE 0 END) AS paid
    FROM user_stage_times
    GROUP BY campaign_name
)
, 

all_campaigns AS (
    SELECT DISTINCT campaign_name
    FROM campaigns
),

campaign_funnel AS (
    SELECT
        c.campaign_name,
        COALESCE(m.visitors, 0) AS visitors,
        COALESCE(m.signups,  0) AS signups,
        COALESCE(m.trials,   0) AS trials,
        COALESCE(m.paid,     0) AS paid
    FROM all_campaigns c
    LEFT JOIN events_metrics m
        ON c.campaign_name = m.campaign_name
)
SELECT
    campaign_name,
    visitors,
    signups,
    trials,
    paid,
    ROUND(signups * 100.0 / NULLIF(visitors, 0), 1) AS signup_rate_pct,
    ROUND(paid    * 100.0 / NULLIF(signups,  0), 1) AS paid_rate_pct,
    ROUND(paid    * 100.0 / NULLIF(SUM(paid) OVER (), 0), 1) AS paid_share_pct
FROM campaign_funnel
ORDER BY paid DESC, campaign_name;
