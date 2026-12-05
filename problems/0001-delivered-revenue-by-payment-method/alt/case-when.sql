-- A CASE expression instead of COALESCE, and GROUP BY 1 to group on the labelled column.
SELECT CASE WHEN payment_method IS NULL THEN 'unknown' ELSE payment_method END AS payment_method,
       COUNT(*) AS orders,
       SUM(amount) AS revenue
FROM orders
WHERE status IN ('delivered')
GROUP BY 1;
