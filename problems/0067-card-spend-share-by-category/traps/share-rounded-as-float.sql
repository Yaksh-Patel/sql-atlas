-- The share is rounded through float8 (ROUND(x * 10) / 10): an exact 12.25 goes to the even digit, 12.2, instead of 12.3.
SELECT merchant_category AS merchant_category, SUM(amount) AS spend, (ROUND((100 * SUM(amount) / SUM(SUM(amount)) OVER ())::float8 * 10) / 10)::numeric AS share_pct
FROM transactions
WHERE direction = 'debit' AND merchant_category IS NOT NULL AND posted_at >= '2025-10-01' AND posted_at < '2025-11-01'
GROUP BY 1 
ORDER BY spend DESC, merchant_category;
