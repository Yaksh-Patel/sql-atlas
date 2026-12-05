-- For each order, a LATERAL subquery fetches the single latest qualifying click (ORDER BY ... LIMIT 1); LEFT JOIN ... ON true keeps orders with none.
SELECT last_click.campaign_id,
       COUNT(*)           AS order_count,
       SUM(o.order_total) AS revenue
FROM orders o
LEFT JOIN LATERAL (
    SELECT k.campaign_id
    FROM clicks k
    WHERE k.visitor_id = o.visitor_id
      AND NOT k.is_bot
      AND k.clicked_at BETWEEN o.ordered_at - INTERVAL '7 days' AND o.ordered_at
    ORDER BY k.clicked_at DESC, k.click_id DESC
    LIMIT 1
) last_click ON true
GROUP BY last_click.campaign_id;
