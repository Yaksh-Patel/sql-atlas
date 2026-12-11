-- Orders are put in order by day and then order_id, ignoring the time of day: on a day with two orders the lower id wins, not the earlier one.
WITH delivered AS (
    SELECT order_id, customer_id, ordered_at, amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at::date, order_id) AS first_amount,
           FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at::date DESC, order_id DESC) AS latest_amount
    FROM orders
    WHERE status = 'delivered'
)
SELECT order_id, customer_id, ordered_at, amount, first_amount, latest_amount, amount - first_amount AS change_from_first
FROM delivered
WHERE ordered_at >= '2025-01-01' AND ordered_at < '2025-07-01';
