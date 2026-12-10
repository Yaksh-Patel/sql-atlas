-- Puts each user in the variant of their first exposure (DISTINCT ON), so users who later saw the other page stay in instead of being left out.
WITH assigned AS (
    SELECT DISTINCT ON (user_id) user_id, variant, exposed_at AS first_exposed_at
    FROM experiment_exposures
    WHERE experiment = 'upgrade_page_annual'
    ORDER BY user_id, exposed_at, exposure_id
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
