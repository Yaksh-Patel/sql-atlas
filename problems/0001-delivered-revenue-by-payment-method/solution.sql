SELECT COALESCE(payment_method, 'unknown') AS payment_method,
       COUNT(*)                            AS orders,
       SUM(amount)                         AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY COALESCE(payment_method, 'unknown');
