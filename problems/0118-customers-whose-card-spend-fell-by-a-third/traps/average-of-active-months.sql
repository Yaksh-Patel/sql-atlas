-- Averages the monthly totals, which skips a month with no purchases instead of counting it as 0.
WITH bounds AS (
    SELECT date_trunc('month', MAX(posted_at)) AS this_month
    FROM transactions
),
monthly AS (
    SELECT a.customer_id,
           date_trunc('month', t.posted_at) AS month,
           date_trunc('month', t.posted_at) >= b.this_month - INTERVAL '3 months' AS is_recent,
           SUM(t.amount) AS total
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    CROSS JOIN bounds b
    WHERE t.direction = 'debit'
      AND t.merchant_category IS NOT NULL
      AND t.posted_at >= b.this_month - INTERVAL '6 months'
      AND t.posted_at <  b.this_month
    GROUP BY 1, 2, 3
),
spend AS (
    SELECT customer_id,
           COALESCE(AVG(total) FILTER (WHERE NOT is_recent), 0) AS earlier,
           COALESCE(AVG(total) FILTER (WHERE is_recent), 0)     AS recent
    FROM monthly
    GROUP BY customer_id
)
SELECT c.customer_id,
       c.full_name,
       ROUND(s.earlier, 2) AS earlier_avg,
       ROUND(s.recent, 2)  AS recent_avg,
       ROUND(100 * (s.recent - s.earlier) / s.earlier, 1) AS change_pct
FROM spend s
JOIN customers c ON c.customer_id = s.customer_id
WHERE s.earlier > 0
  AND s.recent * 3 <= s.earlier * 2;
