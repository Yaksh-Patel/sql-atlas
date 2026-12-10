-- Leaves out the upper end of the window, so touches made after the order (the shopper came back to browse) take a share of its credit.
WITH pairs AS (
    SELECT o.order_id,
           o.order_total,
           t.channel,
           COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM orders o
    LEFT JOIN touches t
           ON t.visitor_id = o.visitor_id
          AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
SELECT channel,
       ROUND(SUM(1.0 / touch_count), 2) AS credited_orders,
       ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM pairs
GROUP BY channel;
