-- Totals each period on its own, then starts from the earlier one, so customers with nothing before are never there and those with nothing since stay as 0.
WITH bounds AS (
    SELECT date_trunc('month', MAX(posted_at)) AS this_month
    FROM transactions
),
purchases AS (
    SELECT a.customer_id, t.amount, t.posted_at
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    WHERE t.direction = 'debit' AND t.merchant_category IS NOT NULL
),
earlier AS (
    SELECT p.customer_id, SUM(p.amount) AS total
    FROM purchases p, bounds b
    WHERE p.posted_at >= b.this_month - INTERVAL '6 months'
      AND p.posted_at <  b.this_month - INTERVAL '3 months'
    GROUP BY p.customer_id
),
recent AS (
    SELECT p.customer_id, SUM(p.amount) AS total
    FROM purchases p, bounds b
    WHERE p.posted_at >= b.this_month - INTERVAL '3 months'
      AND p.posted_at <  b.this_month
    GROUP BY p.customer_id
)
SELECT c.customer_id,
       c.full_name,
       ROUND(e.total / 3, 2)              AS earlier_avg,
       ROUND(COALESCE(r.total, 0) / 3, 2) AS recent_avg,
       ROUND(100.0 * (COALESCE(r.total, 0) - e.total) / e.total, 1) AS change_pct
FROM earlier e
JOIN customers c ON c.customer_id = e.customer_id
LEFT JOIN recent r ON r.customer_id = e.customer_id
WHERE COALESCE(r.total, 0) <= e.total * 2 / 3;
