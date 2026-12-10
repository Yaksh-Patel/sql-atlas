-- Leaves out the 30-day lookback, so every earlier touch the visitor ever made shares the credit, however old.
WITH pairs AS (
    SELECT o.order_id,
           o.order_total,
           t.channel,
           COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM orders o
    LEFT JOIN touches t
           ON t.visitor_id = o.visitor_id
          AND t.touched_at <= o.ordered_at
)
SELECT channel,
       ROUND(SUM(1.0 / touch_count), 2) AS credited_orders,
       ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM pairs
GROUP BY channel;
