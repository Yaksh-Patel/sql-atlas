-- Leaves missing payment methods as NULL instead of 'unknown'.
SELECT payment_method, COUNT(*) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY payment_method;
