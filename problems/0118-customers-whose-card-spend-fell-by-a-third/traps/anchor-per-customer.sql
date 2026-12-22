-- Measures back from each customer's own latest transaction, so someone who stopped is compared on older months.
WITH bounds AS (
    SELECT a.customer_id, date_trunc('month', MAX(t.posted_at)) AS this_month
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    GROUP BY a.customer_id
),
spend AS (
    SELECT a.customer_id,
           COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at <  b.this_month - INTERVAL '3 months'), 0) AS earlier,
           COALESCE(SUM(t.amount) FILTER (WHERE t.posted_at >= b.this_month - INTERVAL '3 months'), 0) AS recent
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    JOIN bounds b ON b.customer_id = a.customer_id
    WHERE t.direction = 'debit'
      AND t.merchant_category IS NOT NULL
      AND t.posted_at >= b.this_month - INTERVAL '6 months'
      AND t.posted_at <  b.this_month
    GROUP BY a.customer_id
)
SELECT c.customer_id,
       c.full_name,
       ROUND(s.earlier / 3, 2) AS earlier_avg,
       ROUND(s.recent / 3, 2)  AS recent_avg,
       ROUND(100 * (s.recent - s.earlier) / s.earlier, 1) AS change_pct
FROM spend s
JOIN customers c ON c.customer_id = s.customer_id
WHERE s.earlier > 0
  AND s.recent * 3 <= s.earlier * 2;
