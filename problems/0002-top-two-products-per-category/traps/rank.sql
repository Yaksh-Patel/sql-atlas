-- RANK() leaves a gap after a tie (1, 1, 3), so a tie for first pushes the next product out.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
)
SELECT category, product_id, revenue
FROM (SELECT *, RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM revenue) r
WHERE rnk <= 2;
