-- DISTINCT ON (order_id) keeps the first row per order in the ORDER BY, which is its latest qualifying click.
WITH credited AS (
    SELECT DISTINCT ON (o.order_id)
           o.order_id, o.order_total, k.campaign_id
    FROM orders o
    LEFT JOIN clicks k
           ON k.visitor_id = o.visitor_id
          AND k.is_bot = false
          AND k.clicked_at <= o.ordered_at
          AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
    ORDER BY o.order_id, k.clicked_at DESC, k.click_id DESC
)
SELECT campaign_id, COUNT(*) AS order_count, SUM(order_total) AS revenue
FROM credited
GROUP BY campaign_id;
