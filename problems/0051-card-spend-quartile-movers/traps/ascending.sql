-- Sorts by spend ascending, so quartile 1 holds the lowest spenders instead of the highest.
WITH spend AS (
    SELECT a.customer_id,
           SUM(t.amount) FILTER (WHERE t.posted_at <  timestamp '2025-07-01') AS h1_spend,
           SUM(t.amount) FILTER (WHERE t.posted_at >= timestamp '2025-07-01') AS h2_spend
    FROM transactions AS t
    JOIN accounts AS a ON a.account_id = t.account_id
    WHERE a.account_type = 'credit_card'
      AND t.direction = 'debit'
      AND t.posted_at >= timestamp '2025-01-01'
      AND t.posted_at <  timestamp '2026-01-01'
    GROUP BY a.customer_id
),
quartiles AS (
    SELECT customer_id,
           NTILE(4) OVER (ORDER BY h1_spend, customer_id) AS h1_quartile,
           NTILE(4) OVER (ORDER BY h2_spend, customer_id) AS h2_quartile
    FROM spend
    WHERE h1_spend IS NOT NULL
      AND h2_spend IS NOT NULL
)
SELECT customer_id, h1_quartile, h2_quartile, h1_quartile - h2_quartile AS places_moved
FROM quartiles
WHERE h1_quartile <> h2_quartile;
