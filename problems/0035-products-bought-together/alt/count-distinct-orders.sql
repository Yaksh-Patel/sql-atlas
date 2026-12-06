-- Self-join the raw lines and let COUNT(DISTINCT order_id) absorb split lines, with scalar subqueries for the counts.
WITH delivered_lines AS (
    SELECT oi.order_id, oi.product_id
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
),
pairs AS (
    SELECT a.product_id AS product_a, b.product_id AS product_b,
           COUNT(DISTINCT a.order_id) AS orders_together
    FROM delivered_lines a
    JOIN delivered_lines b ON b.order_id = a.order_id AND b.product_id > a.product_id
    GROUP BY a.product_id, b.product_id
),
scored AS (
    SELECT product_a, product_b, orders_together,
           ROUND(
               orders_together::numeric
               * (SELECT COUNT(*) FROM orders WHERE status = 'delivered')
               / ((SELECT COUNT(DISTINCT order_id) FROM delivered_lines d WHERE d.product_id = product_a)
                  * (SELECT COUNT(DISTINCT order_id) FROM delivered_lines d WHERE d.product_id = product_b)),
               2) AS lift
    FROM pairs
)
SELECT product_a, product_b, orders_together, lift
FROM scored
ORDER BY orders_together DESC, lift DESC, product_a, product_b
LIMIT 5;
