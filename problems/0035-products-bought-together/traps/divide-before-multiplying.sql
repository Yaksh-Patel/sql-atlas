-- Divides before multiplying: the numeric quotient is cut off, so an exact half like 0.375 comes out a hair below and rounds down.
WITH baskets AS (SELECT DISTINCT oi.order_id, oi.product_id, o.customer_id FROM order_items oi JOIN orders o ON o.order_id = oi.order_id WHERE o.status = 'delivered'),
total AS (SELECT (SELECT COUNT(*) FROM orders WHERE status = 'delivered') AS delivered_orders),
product_orders AS (SELECT product_id, COUNT(*) AS orders_with FROM baskets GROUP BY product_id),
pairs AS (SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together FROM baskets a JOIN baskets b ON b.order_id = a.order_id AND b.product_id > a.product_id GROUP BY a.product_id, b.product_id )
SELECT p.product_a, p.product_b, p.orders_together, ROUND(p.orders_together::numeric / (pa.orders_with * pb.orders_with) * t.delivered_orders, 2) AS lift
FROM pairs p CROSS JOIN total t JOIN product_orders pa ON pa.product_id = p.product_a JOIN product_orders pb ON pb.product_id = p.product_b
ORDER BY orders_together DESC, lift DESC, product_a, product_b LIMIT 5;
