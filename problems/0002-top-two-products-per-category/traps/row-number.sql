-- ROW_NUMBER() breaks ties arbitrarily and keeps exactly two products.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
)
SELECT category, product_id, revenue
FROM (SELECT *, ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC, product_id) AS rn FROM revenue) r
WHERE rn <= 2;
