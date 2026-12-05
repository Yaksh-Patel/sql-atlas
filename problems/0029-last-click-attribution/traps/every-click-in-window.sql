-- Joins every qualifying click and groups by campaign: an order with clicks from several campaigns is
-- credited to all of them, and its total is added once per click.
SELECT k.campaign_id,
       COUNT(DISTINCT o.order_id) AS order_count,
       SUM(o.order_total)         AS revenue
FROM orders o
LEFT JOIN clicks k
       ON k.visitor_id = o.visitor_id
      AND NOT k.is_bot
      AND k.clicked_at <= o.ordered_at
      AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
GROUP BY k.campaign_id;
