-- Counts any upgrade purchase the user ever made, including ones from before they first saw the experiment.
WITH assigned AS (
    SELECT user_id, MIN(variant) AS variant
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id
    HAVING COUNT(DISTINCT variant) = 1
)
SELECT a.variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE a.user_id IN (SELECT user_id FROM events WHERE event_type = 'upgrade_purchase')) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE a.user_id IN (SELECT user_id FROM events WHERE event_type = 'upgrade_purchase')) / COUNT(*), 1) AS conversion_pct
FROM assigned a
GROUP BY a.variant
ORDER BY a.variant;
