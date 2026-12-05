-- Counts whole 24-hour days in the timestamp difference: 23:30 to 00:15 the next morning comes out as 0, and 31 calendar days can come out as 30.
WITH numbered AS (
    SELECT customer_id, ordered_at,
           LAG(ordered_at) OVER w AS prev_at,
           ROW_NUMBER() OVER w AS order_number
    FROM orders
    WHERE status <> 'cancelled'
    WINDOW w AS (PARTITION BY customer_id ORDER BY ordered_at, order_id)
)
SELECT customer_id, prev_at::date AS first_order_date, ordered_at::date AS second_order_date,
       EXTRACT(DAY FROM ordered_at - prev_at) AS days_between
FROM numbered
WHERE order_number = 2 AND EXTRACT(DAY FROM ordered_at - prev_at) <= 30;
