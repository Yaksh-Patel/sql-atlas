-- The series approach with NOT IN: one unreadable (NULL) number in an account makes every NOT IN test for that account unknown, so its gaps disappear.
WITH bounds AS (
    SELECT account_id, MIN(cheque_number) AS lo, MAX(cheque_number) AS hi
    FROM cheques
    WHERE cheque_number IS NOT NULL
    GROUP BY account_id
),
missing AS (
    SELECT b.account_id, n
    FROM bounds b
    CROSS JOIN LATERAL generate_series(b.lo, b.hi) AS n
    WHERE (b.account_id, n) NOT IN (SELECT account_id, cheque_number FROM cheques)
),
runs AS (
    SELECT account_id, n,
           n - ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY n) AS run_key
    FROM missing
)
SELECT account_id, MIN(n) AS first_missing, MAX(n) AS last_missing, COUNT(*) AS missing_count
FROM runs
GROUP BY account_id, run_key
ORDER BY account_id, first_missing;
