-- Keeps every debit, so transfers and direct debits (no merchant category) form a NULL row and swell the total.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
