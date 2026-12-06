-- Takes the median of the intervals themselves (PERCENTILE_CONT accepts interval) and converts only the result to minutes.
WITH firsts AS (
    SELECT visitor_id,
           MIN(CASE WHEN event_type = 'ad_click' THEN occurred_at END) AS t1,
           MIN(CASE WHEN event_type = 'signup'   THEN occurred_at END) AS t2,
           MIN(CASE WHEN event_type = 'purchase' THEN occurred_at END) AS t3
    FROM site_events
    GROUP BY visitor_id
)
SELECT 'click_to_signup' AS transition,
       COUNT(*) AS visitors,
       ROUND(EXTRACT(EPOCH FROM PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY t2 - t1)) / 60, 1) AS median_minutes
FROM firsts
WHERE t2 BETWEEN t1 AND t1 + INTERVAL '7 days'
UNION ALL
SELECT 'signup_to_purchase',
       COUNT(*),
       ROUND(EXTRACT(EPOCH FROM PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY t3 - t2)) / 60, 1)
FROM firsts
WHERE t2 BETWEEN t1 AND t1 + INTERVAL '7 days'
  AND t3 BETWEEN t2 AND t1 + INTERVAL '7 days'
ORDER BY transition;
