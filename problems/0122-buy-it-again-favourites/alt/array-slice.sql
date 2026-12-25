-- Gathers all the names into an array in order, then takes the first three elements.
WITH repeat_buys AS (
    SELECT o.customer_id, oi.product_id, p.name,
           SUM(oi.quantity * oi.unit_price) AS spend
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    JOIN products p     ON p.product_id = oi.product_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id, oi.product_id, p.name
    HAVING COUNT(DISTINCT o.order_id) >= 2
)
SELECT customer_id,
       array_to_string((ARRAY_AGG(name ORDER BY spend DESC, product_id))[1:3], ', ')
         || CASE WHEN COUNT(*) > 3 THEN format(' + %s more', COUNT(*) - 3) ELSE '' END AS favourites,
       SUM(spend) AS repeat_spend
FROM repeat_buys
GROUP BY customer_id
ORDER BY repeat_spend DESC, customer_id;
