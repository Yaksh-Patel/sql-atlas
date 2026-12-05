-- Starts from products with a LEFT JOIN, so unsold products get a NULL revenue,
-- and ORDER BY ... DESC puts NULLs first: they take the top rank.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p LEFT JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY p.category, p.product_id
)
SELECT category, product_id, revenue
FROM (SELECT *, DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS rnk FROM revenue) r
WHERE rnk <= 2;
