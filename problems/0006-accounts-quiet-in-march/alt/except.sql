-- Set difference: all account ids EXCEPT those active in March, then look the type back up.
SELECT a.account_id, a.account_type
FROM accounts AS a
JOIN (
    SELECT account_id FROM accounts
    EXCEPT
    SELECT account_id FROM transactions
    WHERE posted_at >= '2025-03-01' AND posted_at < '2025-04-01'
) AS quiet ON quiet.account_id = a.account_id;
