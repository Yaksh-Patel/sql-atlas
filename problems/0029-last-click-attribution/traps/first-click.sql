-- Orders the clicks oldest first, so each order goes to the visitor's first click in the window, not the last.
WITH candidates AS (
    SELECT o.order_id, o.order_total, k.campaign_id,
           ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY k.clicked_at, k.click_id) AS pick
    FROM orders o
    LEFT JOIN clicks k
           ON k.visitor_id = o.visitor_id
          AND NOT k.is_bot
          AND k.clicked_at <= o.ordered_at
          AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
)
SELECT campaign_id, COUNT(*) AS order_count, SUM(order_total) AS revenue
FROM candidates
WHERE pick = 1
GROUP BY campaign_id;
