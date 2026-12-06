-- Finds the balance before each transaction with a plain LAG, which is NULL on the first one, so a spell that starts with an account's first transaction isn't counted.
WITH balances AS (
    SELECT t.account_id, t.txn_id, t.posted_at,
           a.opening_balance + SUM(CASE WHEN t.direction = 'credit' THEN t.amount ELSE -t.amount END)
               OVER (PARTITION BY t.account_id ORDER BY t.posted_at, t.txn_id) AS balance
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
),
flagged AS (
    SELECT account_id, txn_id, posted_at, balance,
           LAG(balance) OVER (PARTITION BY account_id ORDER BY posted_at, txn_id) AS balance_before
    FROM balances
),
first_negative AS (
    SELECT DISTINCT ON (account_id) account_id, posted_at, txn_id
    FROM flagged
    WHERE balance < 0
    ORDER BY account_id, posted_at, txn_id
)
SELECT f.account_id,
       f.posted_at AS first_negative_at,
       f.txn_id AS first_negative_txn_id,
       MIN(b.balance) AS lowest_balance,
       COUNT(*) FILTER (WHERE b.balance_before >= 0 AND b.balance < 0) AS times_overdrawn
FROM first_negative f
JOIN flagged b ON b.account_id = f.account_id
GROUP BY f.account_id, f.posted_at, f.txn_id
ORDER BY f.account_id;
