-- No window functions: a correlated subquery adds up every earlier-or-same transaction, comparing (posted_at, txn_id) as a pair.
WITH balances AS (
    SELECT t.account_id, t.txn_id, t.posted_at,
           CASE WHEN t.direction = 'credit' THEN t.amount ELSE -t.amount END AS delta,
           a.opening_balance + (
               SELECT SUM(CASE WHEN e.direction = 'credit' THEN e.amount ELSE -e.amount END)
               FROM transactions e
               WHERE e.account_id = t.account_id
                 AND (e.posted_at, e.txn_id) <= (t.posted_at, t.txn_id)
           ) AS balance
    FROM transactions t
    JOIN accounts a ON a.account_id = t.account_id
)
SELECT b.account_id,
       MIN(b.posted_at) AS first_negative_at,
       (SELECT f.txn_id FROM balances f
        WHERE f.account_id = b.account_id AND f.balance < 0
        ORDER BY f.posted_at, f.txn_id LIMIT 1) AS first_negative_txn_id,
       MIN(b.balance) AS lowest_balance,
       SUM(CASE WHEN b.balance - b.delta >= 0 THEN 1 ELSE 0 END) AS times_overdrawn
FROM balances b
WHERE b.balance < 0
GROUP BY b.account_id
ORDER BY b.account_id;
