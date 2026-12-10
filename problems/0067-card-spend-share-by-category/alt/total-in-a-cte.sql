-- Totals each category in a CTE, then divides by the grand total from a scalar subquery over that CTE.
WITH by_category AS (
    SELECT merchant_category, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
      AND posted_at >= '2025-10-01'
      AND posted_at <  '2025-11-01'
    GROUP BY merchant_category
)
SELECT merchant_category,
       spend,
       ROUND(100 * spend / (SELECT SUM(spend) FROM by_category), 1) AS share_pct
FROM by_category
ORDER BY spend DESC, merchant_category;
