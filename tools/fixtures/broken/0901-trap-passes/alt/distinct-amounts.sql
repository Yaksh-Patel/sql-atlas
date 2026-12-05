SELECT customer_id, COUNT(DISTINCT amount) AS orders FROM orders GROUP BY customer_id;
