-- Keeps a product whose revenue equals a top-two amount of any category: the IN list has no category match.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
),
ranked AS (
    SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM revenue
)
SELECT category, product_id, revenue
FROM revenue
WHERE revenue IN (SELECT revenue FROM ranked WHERE rnk <= 2);
