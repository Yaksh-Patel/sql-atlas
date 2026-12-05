-- Numbers the orders with ROW_NUMBER, then joins order 1 to order 2 for the same customer.
WITH numbered AS (
    SELECT customer_id,
           ordered_at::date AS order_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS n
    FROM orders
    WHERE status <> 'cancelled'
)
SELECT f.customer_id, f.order_date AS first_order_date, s.order_date AS second_order_date,
       s.order_date - f.order_date AS days_between
FROM numbered f
JOIN numbered s ON s.customer_id = f.customer_id AND s.n = 2
WHERE f.n = 1
  AND s.order_date - f.order_date <= 30;
