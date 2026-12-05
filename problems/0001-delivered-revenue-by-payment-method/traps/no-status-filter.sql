-- Forgets the delivered filter: counts cancelled, pending and returned orders too.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(*) AS orders, SUM(amount) AS revenue
FROM orders
GROUP BY COALESCE(payment_method, 'unknown');
