-- Uses < for the end of the window, so a step exactly 7 days after the first click is wrongly left out.
WITH firsts AS (
    SELECT visitor_id,
           MIN(occurred_at) FILTER (WHERE event_type = 'ad_click') AS clicked_at,
           MIN(occurred_at) FILTER (WHERE event_type = 'signup')   AS signed_up_at,
           MIN(occurred_at) FILTER (WHERE event_type = 'purchase') AS purchased_at
    FROM site_events
    GROUP BY visitor_id
),
signed AS (
    SELECT *
    FROM firsts
    WHERE signed_up_at >= clicked_at
      AND signed_up_at < clicked_at + INTERVAL '7 days'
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
                 ORDER BY EXTRACT(EPOCH FROM purchased_at - signed_up_at) / 60)::numeric, 1)
FROM signed
WHERE purchased_at >= signed_up_at
  AND purchased_at < clicked_at + INTERVAL '7 days'
ORDER BY transition;
