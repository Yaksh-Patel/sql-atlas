-- LAG with the opening balance as its default gives the balance before each transaction; window aggregates then pick out the rest.
WITH balances AS (
    SELECT t.account_id, t.txn_id, t.posted_at, a.opening_balance,
           a.opening_balance + SUM(CASE WHEN t.direction = 'credit' THEN t.amount ELSE -t.amount END)
               OVER (PARTITION BY t.account_id ORDER BY t.posted_at, t.txn_id) AS balance
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
),
flagged AS (
    SELECT account_id, txn_id, posted_at, balance,
           LAG(balance, 1, opening_balance) OVER (PARTITION BY account_id ORDER BY posted_at, txn_id) AS balance_before,
           ROW_NUMBER() OVER (PARTITION BY account_id, balance < 0 ORDER BY posted_at, txn_id) AS nth_of_kind
    FROM balances
)
SELECT account_id,
       MAX(posted_at) FILTER (WHERE balance < 0 AND nth_of_kind = 1) AS first_negative_at,
       MAX(txn_id) FILTER (WHERE balance < 0 AND nth_of_kind = 1) AS first_negative_txn_id,
       MIN(balance) AS lowest_balance,
       COUNT(*) FILTER (WHERE balance_before >= 0 AND balance < 0) AS times_overdrawn
FROM flagged
GROUP BY account_id
HAVING MIN(balance) < 0
ORDER BY account_id;
