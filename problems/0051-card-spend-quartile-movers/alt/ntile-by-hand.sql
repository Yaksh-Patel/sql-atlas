-- Works out NTILE(4) by hand from each customer's position and the head count: with n customers, the first n % 4 quartiles get one extra.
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
positions AS (
    SELECT customer_id,
           ROW_NUMBER() OVER (ORDER BY h1_spend DESC, customer_id) AS h1_pos,
           ROW_NUMBER() OVER (ORDER BY h2_spend DESC, customer_id) AS h2_pos,
           COUNT(*) OVER () AS n
    FROM spend
    WHERE h1_spend IS NOT NULL AND h2_spend IS NOT NULL
),
sized AS (
    -- big: size of the larger quartiles; extra: how many quartiles are the larger size
    SELECT customer_id, h1_pos, h2_pos, n / 4 + 1 AS big, n % 4 AS extra, n / 4 AS small
    FROM positions
),
quartiles AS (
    SELECT customer_id,
           CASE WHEN h1_pos <= extra * big THEN (h1_pos - 1) / big + 1
                ELSE extra + (h1_pos - extra * big - 1) / small + 1 END AS h1_quartile,
           CASE WHEN h2_pos <= extra * big THEN (h2_pos - 1) / big + 1
                ELSE extra + (h2_pos - extra * big - 1) / small + 1 END AS h2_quartile
    FROM sized
)
SELECT customer_id, h1_quartile, h2_quartile, h1_quartile - h2_quartile AS places_moved
FROM quartiles
WHERE h1_quartile <> h2_quartile;
