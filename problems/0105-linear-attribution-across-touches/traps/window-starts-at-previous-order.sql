-- Starts each order's window after the visitor's previous order, so a touch that already counted for one order never counts for the next, even inside 30 days.
WITH o AS (
    SELECT order_id, visitor_id, ordered_at, order_total,
           LAG(ordered_at) OVER (PARTITION BY visitor_id ORDER BY ordered_at, order_id) AS previous_at
    FROM orders
),
pairs AS (
    SELECT o.order_id,
           o.order_total,
           t.channel,
           COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM o
    LEFT JOIN touches t
           ON t.visitor_id = o.visitor_id
          AND t.touched_at <= o.ordered_at
          AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
          AND (o.previous_at IS NULL OR t.touched_at > o.previous_at)
)
SELECT channel,
       ROUND(SUM(1.0 / touch_count), 2)         AS credited_orders,
       ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM pairs
GROUP BY channel;
