-- Keep a product when fewer than two distinct revenue amounts in its category beat it.
WITH revenue AS (
    SELECT p.category, p.product_id, SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p USING (product_id)
    GROUP BY p.category, p.product_id
)
SELECT r.category, r.product_id, r.revenue
FROM revenue r
WHERE (SELECT COUNT(DISTINCT r2.revenue)
       FROM revenue r2
       WHERE r2.category = r.category AND r2.revenue > r.revenue) < 2;
