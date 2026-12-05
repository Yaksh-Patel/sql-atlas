WITH numbered AS (
    SELECT customer_id,
           ordered_at::date AS order_date,
           LAG(ordered_at::date) OVER w AS prev_date,
           ROW_NUMBER() OVER w AS order_number
    FROM orders
    WHERE status <> 'cancelled'
    WINDOW w AS (PARTITION BY customer_id ORDER BY ordered_at, order_id)
)
SELECT customer_id,
       prev_date AS first_order_date,
       order_date AS second_order_date,
       order_date - prev_date AS days_between
FROM numbered
WHERE order_number = 2
  AND order_date - prev_date <= 30;
