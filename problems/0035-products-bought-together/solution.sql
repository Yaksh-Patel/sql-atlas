WITH baskets AS (
    -- One row per delivered order and product, however many lines the product was split over.
    SELECT DISTINCT oi.order_id, oi.product_id
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id
    WHERE o.status = 'delivered'
),
total AS (
    SELECT COUNT(*) AS delivered_orders FROM orders WHERE status = 'delivered'
),
product_orders AS (
    SELECT product_id, COUNT(*) AS orders_with
    FROM baskets
    GROUP BY product_id
),
pairs AS (
    -- The lower id on the left: each unordered pair once, and never a product with itself.
    SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together
    FROM baskets a
    JOIN baskets b ON b.order_id = a.order_id AND b.product_id > a.product_id
    GROUP BY a.product_id, b.product_id
)
SELECT p.product_a, p.product_b, p.orders_together,
       ROUND(p.orders_together * t.delivered_orders::numeric / (pa.orders_with * pb.orders_with), 2) AS lift
FROM pairs p
CROSS JOIN total t
JOIN product_orders pa ON pa.product_id = p.product_a
JOIN product_orders pb ON pb.product_id = p.product_b
ORDER BY orders_together DESC, lift DESC, product_a, product_b
LIMIT 5;
