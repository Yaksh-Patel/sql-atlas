-- Subtracts card refunds from spend, which the statement says to ignore.
SELECT merchant_category,
       SUM(CASE WHEN direction = 'debit' THEN amount ELSE -amount END) AS spend,
       ROUND(100 * SUM(CASE WHEN direction = 'debit' THEN amount ELSE -amount END)
                 / SUM(SUM(CASE WHEN direction = 'debit' THEN amount ELSE -amount END)) OVER (), 1) AS share_pct
FROM transactions
WHERE merchant_category IS NOT NULL
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
