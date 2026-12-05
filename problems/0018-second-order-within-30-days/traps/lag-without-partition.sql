-- LAG has no PARTITION BY, so a customer's "first order" can be whichever order anyone placed just before their second.
WITH numbered AS (
    SELECT customer_id,
           ordered_at::date AS order_date,
           LAG(ordered_at::date) OVER (ORDER BY ordered_at, order_id) AS prev_date,
           ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS order_number
    FROM orders
    WHERE status <> 'cancelled'
)
SELECT customer_id, prev_date AS first_order_date, order_date AS second_order_date,
       order_date - prev_date AS days_between
FROM numbered
WHERE order_number = 2 AND order_date - prev_date <= 30;
