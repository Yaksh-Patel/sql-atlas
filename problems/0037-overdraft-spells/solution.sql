WITH balances AS (
    SELECT t.account_id, t.txn_id, t.posted_at, s.delta,
           a.opening_balance + SUM(s.delta) OVER (
               PARTITION BY t.account_id
               ORDER BY t.posted_at, t.txn_id
           ) AS balance
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
    CROSS JOIN LATERAL (
        SELECT CASE WHEN t.direction = 'credit' THEN t.amount ELSE -t.amount END AS delta
    ) s
),
first_negative AS (
    SELECT DISTINCT ON (account_id) account_id, posted_at, txn_id
    FROM balances
    WHERE balance < 0
    ORDER BY account_id, posted_at, txn_id
),
spells AS (
    -- The balance before a transaction is its balance after, minus its own effect.
    SELECT account_id,
           MIN(balance) AS lowest_balance,
           COUNT(*) FILTER (WHERE balance - delta >= 0 AND balance < 0) AS times_overdrawn
    FROM balances
    GROUP BY account_id
)
SELECT f.account_id,
       f.posted_at AS first_negative_at,
       f.txn_id AS first_negative_txn_id,
       s.lowest_balance,
       s.times_overdrawn
FROM first_negative f
JOIN spells s ON s.account_id = f.account_id
ORDER BY f.account_id;
