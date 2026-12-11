-- Takes each first event by the smallest event_id, not the earliest occurred_at.
WITH n AS (SELECT *, ROW_NUMBER() OVER (PARTITION BY visitor_id, event_type ORDER BY event_id) AS rn FROM site_events),
firsts AS (SELECT visitor_id, MIN(occurred_at) FILTER (WHERE event_type = 'ad_click') AS t1, MIN(occurred_at) FILTER (WHERE event_type = 'signup') AS t2, MIN(occurred_at) FILTER (WHERE event_type = 'purchase') AS t3 FROM n WHERE rn = 1 GROUP BY 1)
SELECT 'click_to_signup' AS transition, COUNT(*) AS visitors, ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM t2 - t1) / 60)::numeric, 1) AS median_minutes
FROM firsts WHERE t2 >= t1 AND t2 <= t1 + INTERVAL '7 days'
UNION ALL
SELECT 'signup_to_purchase', COUNT(*), ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY EXTRACT(EPOCH FROM t3 - t2) / 60)::numeric, 1)
FROM firsts WHERE t2 >= t1 AND t2 <= t1 + INTERVAL '7 days' AND t3 >= t2 AND t3 <= t1 + INTERVAL '7 days'
ORDER BY transition;
