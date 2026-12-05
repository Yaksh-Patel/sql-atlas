-- Treats "not cancelled" as "delivered": keeps pending, shipped and returned orders.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(*) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status <> 'cancelled'
GROUP BY COALESCE(payment_method, 'unknown');
