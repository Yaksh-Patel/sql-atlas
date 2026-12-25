-- Adds up each order's lines first, then counts orders per product with a window instead of HAVING.
WITH per_order AS (
    SELECT o.customer_id, oi.product_id, o.order_id,
           SUM(oi.quantity * oi.unit_price) AS spend
    FROM orders o
    JOIN order_items oi ON oi.order_id = o.order_id
    WHERE o.status = 'delivered'
    GROUP BY o.customer_id, oi.product_id, o.order_id
),
counted AS (
    SELECT customer_id, product_id, spend,
           COUNT(*) OVER (PARTITION BY customer_id, product_id) AS times
    FROM per_order
),
placed AS (
    SELECT customer_id, product_id, SUM(spend) AS spend,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY SUM(spend) DESC, product_id) AS place,
           COUNT(*) OVER (PARTITION BY customer_id) AS products
    FROM counted
    WHERE times >= 2
    GROUP BY customer_id, product_id
)
SELECT pl.customer_id,
       STRING_AGG(CASE WHEN pl.place <= 3 THEN p.name END, ', ' ORDER BY pl.place)
         || CASE WHEN MAX(pl.products) > 3 THEN ' + ' || (MAX(pl.products) - 3) || ' more' ELSE '' END AS favourites,
       SUM(pl.spend) AS repeat_spend
FROM placed pl
JOIN products p ON p.product_id = pl.product_id
GROUP BY pl.customer_id
ORDER BY repeat_spend DESC, pl.customer_id;
