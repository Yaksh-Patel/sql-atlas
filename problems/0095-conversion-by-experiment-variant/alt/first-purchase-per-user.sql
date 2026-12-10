-- Compares each user's first exposure with their latest purchase: if the latest purchase is not before the first exposure, at least one purchase came at or after it.
WITH assigned AS (
    SELECT user_id,
           MIN(variant)    AS variant,
           MAX(variant)    AS other_variant,
           MIN(exposed_at) AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id
),
last_purchase AS (
    SELECT user_id, MAX(occurred_at) AS last_bought_at
    FROM events
    WHERE event_type = 'upgrade_purchase'
    GROUP BY user_id
)
SELECT a.variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE lp.last_bought_at >= a.first_exposed_at) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE lp.last_bought_at >= a.first_exposed_at) / COUNT(*), 1) AS conversion_pct
FROM assigned a
LEFT JOIN last_purchase lp ON lp.user_id = a.user_id
WHERE a.variant = a.other_variant
GROUP BY a.variant
ORDER BY a.variant;
