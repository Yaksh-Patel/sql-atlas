-- Counts how many calendar months each purchase lies before the latest month (1 to 6), so the periods are plain number ranges instead of dates.
WITH latest AS (
    SELECT EXTRACT(YEAR FROM MAX(posted_at)) * 12 + EXTRACT(MONTH FROM MAX(posted_at)) AS month_no
    FROM transactions
),
purchases AS (
    SELECT a.customer_id, t.amount,
           l.month_no - (EXTRACT(YEAR FROM t.posted_at) * 12 + EXTRACT(MONTH FROM t.posted_at)) AS months_ago
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    CROSS JOIN latest l
    WHERE t.direction = 'debit' AND t.merchant_category IS NOT NULL
),
totals AS (
    SELECT c.customer_id, c.full_name,
           SUM(CASE WHEN p.months_ago BETWEEN 4 AND 6 THEN p.amount ELSE 0 END) AS earlier,
           SUM(CASE WHEN p.months_ago BETWEEN 1 AND 3 THEN p.amount ELSE 0 END) AS recent
    FROM customers c
    JOIN purchases p ON p.customer_id = c.customer_id
    GROUP BY c.customer_id, c.full_name
)
SELECT customer_id, full_name,
       ROUND(earlier / 3, 2) AS earlier_avg,
       ROUND(recent / 3, 2)  AS recent_avg,
       ROUND((recent - earlier) * 100 / earlier, 1) AS change_pct
FROM totals
WHERE earlier > 0
  AND earlier - recent >= earlier / 3;
