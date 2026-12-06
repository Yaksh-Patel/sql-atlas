-- Lift written as support(A and B) / (support(A) * support(B)), with each support a share of delivered orders, and the top five picked with ROW_NUMBER.
WITH baskets AS (
    SELECT DISTINCT oi.order_id, oi.product_id
    FROM order_items oi
    JOIN orders o ON o.order_id = oi.order_id AND o.status = 'delivered'
),
n AS (SELECT COUNT(*)::numeric AS total FROM orders WHERE status = 'delivered'),
support AS (
    SELECT product_id, COUNT(*) / (SELECT total FROM n) AS s
    FROM baskets
    GROUP BY product_id
),
pairs AS (
    SELECT a.product_id AS product_a, b.product_id AS product_b, COUNT(*) AS orders_together
    FROM baskets a
    JOIN baskets b ON a.order_id = b.order_id AND a.product_id < b.product_id
    GROUP BY 1, 2
),
ranked AS (
    SELECT p.product_a, p.product_b, p.orders_together,
           ROUND((p.orders_together / (SELECT total FROM n)) / (sa.s * sb.s), 2) AS lift
    FROM pairs p
    JOIN support sa ON sa.product_id = p.product_a
    JOIN support sb ON sb.product_id = p.product_b
),
numbered AS (
    SELECT *, ROW_NUMBER() OVER (ORDER BY orders_together DESC, lift DESC, product_a, product_b) AS rn
    FROM ranked
)
SELECT product_a, product_b, orders_together, lift
FROM numbered
WHERE rn <= 5
ORDER BY rn;
