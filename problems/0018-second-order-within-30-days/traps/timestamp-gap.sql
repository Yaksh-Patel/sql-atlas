-- Tests the gap on full timestamps: 1 March 09:00 to 31 March 18:00 is more than 30 days, though the dates are 30 days apart.
WITH numbered AS (
    SELECT customer_id, ordered_at,
           LAG(ordered_at) OVER w AS prev_at,
           ROW_NUMBER() OVER w AS order_number
    FROM orders
    WHERE status <> 'cancelled'
    WINDOW w AS (PARTITION BY customer_id ORDER BY ordered_at, order_id)
)
SELECT customer_id, prev_at::date AS first_order_date, ordered_at::date AS second_order_date,
       ordered_at::date - prev_at::date AS days_between
FROM numbered
WHERE order_number = 2 AND ordered_at - prev_at <= interval '30 days';
