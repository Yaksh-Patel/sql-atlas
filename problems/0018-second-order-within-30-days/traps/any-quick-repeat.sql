-- Keeps every pair of consecutive orders within 30 days, not just the first and second, so a quick third order counts.
WITH numbered AS (
    SELECT customer_id,
           ordered_at::date AS order_date,
           LAG(ordered_at::date) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id) AS prev_date
    FROM orders
    WHERE status <> 'cancelled'
)
SELECT customer_id, prev_date AS first_order_date, order_date AS second_order_date,
       order_date - prev_date AS days_between
FROM numbered
WHERE order_date - prev_date <= 30;
