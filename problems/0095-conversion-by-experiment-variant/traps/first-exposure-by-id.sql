-- Takes the exposure with the lowest exposure_id as the first exposure instead of the earliest exposed_at.
WITH assigned AS (
    SELECT user_id,
           MIN(variant)    AS variant,
           (ARRAY_AGG(exposed_at ORDER BY exposure_id))[1] AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id
    HAVING COUNT(DISTINCT variant) = 1
),
flagged AS (
    SELECT a.variant,
           EXISTS (SELECT 1
                   FROM events e
                   WHERE e.user_id = a.user_id
                     AND e.event_type = 'upgrade_purchase'
                     AND e.occurred_at >= a.first_exposed_at) AS bought
    FROM assigned a
)
SELECT variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE bought) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE bought) / COUNT(*), 1) AS conversion_pct
FROM flagged
GROUP BY variant
ORDER BY variant;
