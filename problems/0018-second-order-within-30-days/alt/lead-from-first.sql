-- Looks forward instead: keeps each customer's first order and reads the second with LEAD.
WITH numbered AS (
    SELECT customer_id,
           ordered_at::date AS order_date,
           LEAD(ordered_at::date) OVER w AS next_date,
           ROW_NUMBER() OVER w AS order_number
    FROM orders
    WHERE status <> 'cancelled'
    WINDOW w AS (PARTITION BY customer_id ORDER BY ordered_at, order_id)
)
SELECT customer_id, order_date AS first_order_date, next_date AS second_order_date,
       next_date - order_date AS days_between
FROM numbered
WHERE order_number = 1
  AND next_date - order_date <= 30;
