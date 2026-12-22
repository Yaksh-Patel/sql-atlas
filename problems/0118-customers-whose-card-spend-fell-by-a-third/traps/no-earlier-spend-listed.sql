-- Avoids the division by zero but keeps customers with no spend in either period.
WITH bounds AS (
    SELECT date_trunc('month', MAX(posted_at)) AS this_month
    FROM transactions
),
spend AS (
    SELECT c.customer_id, c.full_name,
           COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at <  b.this_month - INTERVAL '3 months'), 0) AS earlier,
           COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at >= b.this_month - INTERVAL '3 months'), 0) AS recent
    FROM customers c
    CROSS JOIN bounds b
    LEFT JOIN accounts a ON a.customer_id = c.customer_id
    LEFT JOIN transactions t
           ON t.account_id = a.account_id
          AND t.direction = 'debit'
          AND t.merchant_category IS NOT NULL
          AND t.posted_at >= b.this_month - INTERVAL '6 months'
          AND t.posted_at <  b.this_month
    GROUP BY c.customer_id, c.full_name
)
SELECT customer_id,
       full_name,
       ROUND(earlier / 3, 2) AS earlier_avg,
       ROUND(recent / 3, 2)  AS recent_avg,
       ROUND(100 * (recent - earlier) / NULLIF(earlier, 0), 1) AS change_pct
FROM spend
WHERE recent * 3 <= earlier * 2;
