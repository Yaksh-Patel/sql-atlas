-- Credits the touched orders through an inner join and a correlated count of each order's touches, then adds the orders with no touch in their window as a separate NULL row with UNION ALL.
WITH credited AS (
    SELECT o.order_id, o.order_total, t.channel,
           (SELECT COUNT(*)
            FROM touches t2
            WHERE t2.visitor_id = o.visitor_id
              AND t2.touched_at <= o.ordered_at
              AND t2.touched_at >= o.ordered_at - INTERVAL '30 days') AS touch_count
    FROM orders o
    JOIN touches t
      ON t.visitor_id = o.visitor_id
     AND t.touched_at <= o.ordered_at
     AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
SELECT channel,
       ROUND(SUM(1.0 / touch_count), 2)         AS credited_orders,
       ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM credited
GROUP BY channel
UNION ALL
SELECT NULL, COUNT(*), SUM(o.order_total)
FROM orders o
WHERE NOT EXISTS (
    SELECT 1 FROM touches t
    WHERE t.visitor_id = o.visitor_id
      AND t.touched_at <= o.ordered_at
      AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
HAVING COUNT(*) > 0;
