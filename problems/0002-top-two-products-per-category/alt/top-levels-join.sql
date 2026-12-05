-- Find the two highest distinct revenue levels per category, then join products back to them.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM products p
    JOIN order_items oi ON oi.product_id = p.product_id
    GROUP BY 1, 2
),
levels AS (
    SELECT category, revenue,
           ROW_NUMBER() OVER (PARTITION BY category ORDER BY revenue DESC) AS level
    FROM (SELECT DISTINCT category, revenue FROM revenue) d
)
SELECT r.category, r.product_id, r.revenue
FROM revenue r
JOIN levels l ON l.category = r.category AND l.revenue = r.revenue
WHERE l.level <= 2;
