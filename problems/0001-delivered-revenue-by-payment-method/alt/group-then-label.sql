-- Group on the raw column (NULLs form one group), then label the NULL group.
SELECT COALESCE(payment_method, 'unknown') AS payment_method,
       COUNT(order_id) AS orders,
       SUM(amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY payment_method;
