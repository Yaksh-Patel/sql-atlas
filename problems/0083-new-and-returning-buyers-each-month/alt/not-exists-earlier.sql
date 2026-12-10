-- Calls a buyer new in a month when NOT EXISTS any order of theirs before that month began.
WITH buyers AS (
    SELECT DISTINCT customer_id, date_trunc('month', ordered_at)::date AS order_month
    FROM orders
    WHERE ordered_at >= '2025-01-01' AND ordered_at < '2026-01-01'
),
labelled AS (
    SELECT b.order_month,
           NOT EXISTS (SELECT 1
                       FROM orders o
                       WHERE o.customer_id = b.customer_id
                         AND o.ordered_at < b.order_month) AS is_new
    FROM buyers b
)
SELECT order_month,
       SUM(CASE WHEN is_new THEN 1 ELSE 0 END) AS new_buyers,
       SUM(CASE WHEN is_new THEN 0 ELSE 1 END) AS returning_buyers
FROM labelled
GROUP BY order_month
ORDER BY order_month;
