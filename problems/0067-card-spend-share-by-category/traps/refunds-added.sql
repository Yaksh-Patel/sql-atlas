-- Leaves out the direction filter, so card refunds (credits) are added to spend as if they were purchases.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE merchant_category IS NOT NULL
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
