-- Counts exposure rows instead of users: a user who saw the page five times counts five times, and so do their purchases.
SELECT x.variant,
       COUNT(*) AS users,
       COUNT(*) FILTER (WHERE EXISTS (SELECT 1
                                      FROM events e
                                      WHERE e.user_id = x.user_id
                                        AND e.event_type = 'upgrade_purchase'
                                        AND e.occurred_at >= x.exposed_at)) AS converted,
       ROUND(100.0 * COUNT(*) FILTER (WHERE EXISTS (SELECT 1
                                                    FROM events e
                                                    WHERE e.user_id = x.user_id
                                                      AND e.event_type = 'upgrade_purchase'
                                                      AND e.occurred_at >= x.exposed_at)) / COUNT(*), 1) AS conversion_pct
FROM experiment_exposures x
WHERE x.experiment = 'upgrade_page_annual'
  AND x.user_id NOT IN (SELECT user_id
                        FROM experiment_exposures
                        WHERE experiment = 'upgrade_page_annual'
                        GROUP BY user_id
                        HAVING COUNT(DISTINCT variant) > 1)
GROUP BY x.variant
ORDER BY x.variant;
