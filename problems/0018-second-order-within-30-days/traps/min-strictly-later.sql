-- Finds the second order as the earliest one after MIN(ordered_at), so an order placed at the same moment as the first is skipped.
WITH firsts AS (
    SELECT customer_id, MIN(ordered_at) AS first_at
    FROM orders
    WHERE status <> 'cancelled'
    GROUP BY customer_id
),
seconds AS (
    SELECT f.customer_id, f.first_at, MIN(o.ordered_at) AS second_at
    FROM firsts f
    JOIN orders o ON o.customer_id = f.customer_id
                 AND o.status <> 'cancelled'
                 AND o.ordered_at > f.first_at
    GROUP BY f.customer_id, f.first_at
)
SELECT customer_id, first_at::date AS first_order_date, second_at::date AS second_order_date,
       second_at::date - first_at::date AS days_between
FROM seconds
WHERE second_at::date - first_at::date <= 30;
