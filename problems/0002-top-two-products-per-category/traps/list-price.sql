-- Uses the catalogue price instead of the price actually paid.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * p.list_price) AS revenue
    FROM order_items oi JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
)
SELECT category, product_id, revenue
FROM (SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM revenue) r
WHERE rnk <= 2;
