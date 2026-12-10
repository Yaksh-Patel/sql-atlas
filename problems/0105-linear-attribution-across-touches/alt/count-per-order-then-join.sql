-- No window function: pair orders with their touches, count each order's touches with GROUP BY in a second CTE, then join the counts back to the pairs.
WITH pairs AS (
    SELECT o.order_id, o.order_total, t.touch_id, t.channel
    FROM orders o
    LEFT JOIN touches t
           ON t.visitor_id = o.visitor_id
          AND t.touched_at BETWEEN o.ordered_at - INTERVAL '30 days' AND o.ordered_at
),
counts AS (
    SELECT order_id, COUNT(*) AS touch_count
    FROM pairs
    GROUP BY order_id
)
SELECT p.channel,
       ROUND(SUM(1.0 / c.touch_count), 2)           AS credited_orders,
       ROUND(SUM(p.order_total / c.touch_count), 2) AS credited_revenue
FROM pairs p
JOIN counts c ON c.order_id = p.order_id
GROUP BY p.channel;
