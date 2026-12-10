-- Takes LAG(spend, 12) over the months that have purchases, so whenever a month is missing the twelfth row back is not the same month last year.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
),
compared AS (
    SELECT month, spend, LAG(spend, 12) OVER (ORDER BY month) AS prev_spend
    FROM monthly
)
SELECT month,
       spend,
       COALESCE(prev_spend, 0) AS spend_year_before,
       ROUND(100 * (spend - prev_spend) / prev_spend, 1) AS growth_pct
FROM compared
WHERE month >= '2025-01-01'
  AND month <  '2026-01-01'
ORDER BY month;
