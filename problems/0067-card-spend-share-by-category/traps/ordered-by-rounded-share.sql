-- Orders by the rounded share instead of spend, so two categories that both show 10.0 fall back to name order.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND merchant_category IS NOT NULL
  AND posted_at >= '2025-10-01'
  AND posted_at <  '2025-11-01'
GROUP BY merchant_category
ORDER BY share_pct DESC, merchant_category;
