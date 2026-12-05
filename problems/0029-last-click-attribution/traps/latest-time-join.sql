-- Finds each order's latest click time, then joins clicks back on that time: two clicks at the same
-- second both match, so one order is credited to two campaigns and counted twice.
WITH last_time AS (
    SELECT o.order_id, o.visitor_id, o.order_total, MAX(k.clicked_at) AS last_at
    FROM orders o
    LEFT JOIN clicks k
           ON k.visitor_id = o.visitor_id
          AND NOT k.is_bot
          AND k.clicked_at <= o.ordered_at
          AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
    GROUP BY o.order_id, o.visitor_id, o.order_total
)
SELECT k.campaign_id, COUNT(*) AS order_count, SUM(l.order_total) AS revenue
FROM last_time l
LEFT JOIN clicks k
       ON k.visitor_id = l.visitor_id
      AND k.clicked_at = l.last_at
      AND NOT k.is_bot
GROUP BY k.campaign_id;
