-- LEFT JOINs the purchases and counts the joined rows: a user who bought twice after seeing the page counts as two conversions.
WITH assigned AS (
    SELECT user_id, MIN(variant) AS variant, MIN(exposed_at) AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id
    HAVING COUNT(DISTINCT variant) = 1
)
SELECT a.variant,
       COUNT(DISTINCT a.user_id) AS users,
       COUNT(e.event_id) AS converted,
       ROUND(100.0 * COUNT(e.event_id) / COUNT(DISTINCT a.user_id), 1) AS conversion_pct
FROM assigned a
LEFT JOIN events e
       ON e.user_id = a.user_id
      AND e.event_type = 'upgrade_purchase'
      AND e.occurred_at >= a.first_exposed_at
GROUP BY a.variant
ORDER BY a.variant;
