-- Lists every number from each account's lowest to highest, keeps the ones never presented (NOT EXISTS), and groups consecutive missing numbers into runs with n - ROW_NUMBER().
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
    WHERE NOT EXISTS (SELECT 1 FROM cheques c
                      WHERE c.account_id = b.account_id AND c.cheque_number = n)
),
runs AS (
    SELECT account_id, n,
           n - ROW_NUMBER() OVER (PARTITION BY account_id ORDER BY n) AS run_key
    FROM missing
)
SELECT account_id,
       MIN(n)   AS first_missing,
       MAX(n)   AS last_missing,
       COUNT(*) AS missing_count
FROM runs
GROUP BY account_id, run_key
ORDER BY account_id, first_missing;
