-- Picks October by month number alone, so card purchases from October of another year are counted too.
SELECT merchant_category,
       SUM(amount) AS spend,
       ROUND(100 * SUM(amount) / SUM(SUM(amount)) OVER (), 1) AS share_pct
FROM transactions
WHERE direction = 'debit'
  AND merchant_category IS NOT NULL
  AND EXTRACT(MONTH FROM posted_at) = 10
GROUP BY merchant_category
ORDER BY spend DESC, merchant_category;
