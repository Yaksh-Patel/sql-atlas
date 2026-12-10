-- Groups by user and variant, so a user who saw both pages is counted in both variants instead of being left out.
WITH assigned AS (
    SELECT user_id, variant, MIN(exposed_at) AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    GROUP BY user_id, variant
)
SELECT a.variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE EXISTS (SELECT 1
                                      FROM events e
                                      WHERE e.user_id = a.user_id
                                        AND e.event_type = 'upgrade_purchase'
                                        AND e.occurred_at >= a.first_exposed_at)) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE EXISTS (SELECT 1
                                                    FROM events e
                                                    WHERE e.user_id = a.user_id
                                                      AND e.event_type = 'upgrade_purchase'
                                                      AND e.occurred_at >= a.first_exposed_at)) / COUNT(*), 1) AS conversion_pct
FROM assigned a
GROUP BY a.variant
ORDER BY a.variant;
