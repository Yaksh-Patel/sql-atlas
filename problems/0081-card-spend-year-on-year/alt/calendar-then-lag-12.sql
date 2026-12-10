-- Builds every month of 2024 and 2025 with generate_series, fills months without purchases with 0, and only then takes LAG(spend, 12): with no gaps, 12 rows back is exactly a year back.
WITH monthly AS (
    SELECT date_trunc('month', posted_at)::date AS month, SUM(amount) AS spend
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
),
calendar AS (
    SELECT gs::date AS month
    FROM generate_series('2024-01-01'::date, '2025-12-01'::date, interval '1 month') AS gs
),
filled AS (
    SELECT c.month, COALESCE(m.spend, 0) AS spend
    FROM calendar c
    LEFT JOIN monthly m ON m.month = c.month
),
compared AS (
    SELECT month, spend, LAG(spend, 12) OVER (ORDER BY month) AS spend_year_before
    FROM filled
)
SELECT month,
       spend,
       spend_year_before,
       ROUND(100 * (spend - spend_year_before) / NULLIF(spend_year_before, 0), 1) AS growth_pct
FROM compared
WHERE month >= '2025-01-01'
  AND spend > 0
ORDER BY month;
