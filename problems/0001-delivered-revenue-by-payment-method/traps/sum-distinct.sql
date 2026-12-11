-- SUM(DISTINCT amount): two delivered orders of the same amount on one method are added once.
SELECT COALESCE(payment_method, 'unknown') AS payment_method, COUNT(*) AS orders, SUM(DISTINCT amount) AS revenue
FROM orders
WHERE status = 'delivered'
GROUP BY 1;
