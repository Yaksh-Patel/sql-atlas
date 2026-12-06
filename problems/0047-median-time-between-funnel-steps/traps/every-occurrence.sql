-- Joins every click to every later signup (and on to every purchase) instead of using each visitor's first events, so repeated clicks, signups and purchases each add a gap.
WITH clicks AS (
    SELECT visitor_id, occurred_at FROM site_events WHERE event_type = 'ad_click'
),
signups AS (
    SELECT visitor_id, occurred_at FROM site_events WHERE event_type = 'signup'
),
purchases AS (
    SELECT visitor_id, occurred_at FROM site_events WHERE event_type = 'purchase'
),
signed AS (
    SELECT c.visitor_id, c.occurred_at AS clicked_at, s.occurred_at AS signed_up_at
    FROM clicks c
    JOIN signups s
      ON s.visitor_id = c.visitor_id
     AND s.occurred_at >= c.occurred_at
     AND s.occurred_at <= c.occurred_at + INTERVAL '7 days'
)
SELECT 'click_to_signup' AS transition,
       COUNT(*) AS visitors,
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (
                 ORDER BY EXTRACT(EPOCH FROM signed_up_at - clicked_at) / 60)::numeric, 1) AS median_minutes
FROM signed
UNION ALL
SELECT 'signup_to_purchase',
       COUNT(*),
       ROUND(PERCENTILE_CONT(0.5) WITHIN GROUP (
                 ORDER BY EXTRACT(EPOCH FROM p.occurred_at - s.signed_up_at) / 60)::numeric, 1)
FROM signed s
JOIN purchases p
  ON p.visitor_id = s.visitor_id
 AND p.occurred_at >= s.signed_up_at
 AND p.occurred_at <= s.clicked_at + INTERVAL '7 days'
ORDER BY transition;
