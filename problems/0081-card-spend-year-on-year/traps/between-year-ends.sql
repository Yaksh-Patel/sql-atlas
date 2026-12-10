-- Picks each year with BETWEEN 'YYYY-01-01' AND 'YYYY-12-31', which stops at midnight at the start of 31 December and loses that day's purchases.
WITH by_month AS (
    SELECT EXTRACT(MONTH FROM posted_at)::int AS m,
           COALESCE(SUM(amount) FILTER (WHERE posted_at BETWEEN '2025-01-01' AND '2025-12-31'), 0) AS spend,
           COALESCE(SUM(amount) FILTER (WHERE posted_at BETWEEN '2024-01-01' AND '2024-12-31'), 0) AS spend_year_before
    FROM transactions
    WHERE direction = 'debit'
      AND merchant_category IS NOT NULL
    GROUP BY 1
)
SELECT make_date(2025, m, 1) AS month,
       spend,
       spend_year_before,
       ROUND(100 * (spend - spend_year_before) / NULLIF(spend_year_before, 0), 1) AS growth_pct
FROM by_month
WHERE spend > 0
ORDER BY month;
