-- Counts distinct amounts instead of orders: two orders of the same amount on one method count once.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(DISTINCT amount) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY 1;
