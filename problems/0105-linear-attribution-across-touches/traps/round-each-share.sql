-- Rounds each touch's share to the penny before adding them up, so three thirds of an order make 0.99, not 1.00, and the totals drift.
WITH pairs AS (
    SELECT o.order_id,
           o.order_total,
           t.channel,
           COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM orders o
    LEFT JOIN touches t
           ON t.visitor_id = o.visitor_id
          AND t.touched_at <= o.ordered_at
          AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
SELECT channel,
       ROUND(SUM(ROUND(1.0 / touch_count, 2)), 2) AS credited_orders,
       ROUND(SUM(ROUND(order_total / touch_count, 2)), 2) AS credited_revenue
FROM pairs
GROUP BY channel;
