-- Computes each category's share of the number of purchases instead of the money spent.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND merchant_category IS NOT NULL
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
