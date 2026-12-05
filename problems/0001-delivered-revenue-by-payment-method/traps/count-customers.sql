-- Counts customers instead of orders: a repeat customer is counted once.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(DISTINCT customer_id) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY COALESCE(payment_method, 'unknown');
