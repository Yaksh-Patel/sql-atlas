-- Divides by the sum of every amount in the table (all months, credits and non-card payments), not by October's card spend.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / (SELECT SUM(amount) FROM transactions), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND merchant_category IS NOT NULL
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
