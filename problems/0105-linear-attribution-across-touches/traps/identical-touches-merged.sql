-- De-duplicates touches on visitor, channel and time first, so two touches of one channel at the same second get one share.
WITH t AS (SELECT DISTINCT visitor_id, channel, touched_at FROM touches),
pairs AS (
    SELECT o.order_id, o.order_total, t.channel, COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
    FROM orders o LEFT JOIN t ON t.visitor_id = o.visitor_id
     AND t.touched_at <= o.ordered_at AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
)
SELECT channel, ROUND(SUM(1.0 / touch_count), 2) AS credited_orders, ROUND(SUM(order_total / touch_count), 2) AS credited_revenue
FROM pairs GROUP BY channel;
