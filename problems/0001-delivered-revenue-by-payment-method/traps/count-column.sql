-- COUNT(payment_method) skips NULLs, so the 'unknown' group reports 0 orders.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(payment_method) AS orders, SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY COALESCE(payment_method, 'unknown');
