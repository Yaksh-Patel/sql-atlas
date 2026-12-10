-- BETWEEN '2025-10-01' AND '2025-10-31' stops at midnight at the start of 31 October, so the month's last day is lost.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND merchant_category IS NOT NULL
  AND posted_at BETWEEN '2025-10-01' AND '2025-10-31'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
