-- Places products by how many orders include them, not by spend.
WITH repeat_buys AS (
    -- One row per customer and product bought in two or more delivered orders.
    SELECT o.customer_id,
           oi.product_id,
           p.name,
           SUM(oi.quantity * oi.unit_price) AS spend,
           COUNT(DISTINCT o.order_id) AS times
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id, oi.product_id, p.name
    HAVING COUNT(DISTINCT o.order_id) >= 2
),
placed AS (
    SELECT customer_id, name, spend,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY times DESC, spend DESC, product_id) AS place
    FROM repeat_buys
)
SELECT customer_id,
       STRING_AGG(name, ', ' ORDER BY place) FILTER (WHERE place <= 3)
         || CASE WHEN COUNT(*) > 3 THEN ' + ' || (COUNT(*) - 3) || ' more' ELSE '' END AS favourites,
       SUM(spend) AS repeat_spend
FROM placed
GROUP BY customer_id
ORDER BY repeat_spend DESC, customer_id;
