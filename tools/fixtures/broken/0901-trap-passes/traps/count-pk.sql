-- COUNT(order_id) on a NOT NULL primary key is the same as COUNT(*): no test can catch it.
SELECT customer_id, COUNT(order_id) AS orders FROM orders GROUP BY customer_id;
