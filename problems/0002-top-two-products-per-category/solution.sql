WITH revenue AS (
    SELECT p.category,
           p.product_id,
           SUM(oi.quantity * oi.unit_price) AS revenue
    FROM order_items oi
    JOIN products p ON p.product_id = oi.product_id
    GROUP BY p.category, p.product_id
),
ranked AS (
    SELECT category, product_id, revenue,
           DENSE_RANK() OVER (PARTITION BY category ORDER BY revenue DESC) AS revenue_rank
    FROM revenue
)
SELECT category, product_id, revenue
FROM ranked
WHERE revenue_rank <= 2;
