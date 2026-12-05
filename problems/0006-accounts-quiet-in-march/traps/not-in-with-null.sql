-- NOT IN with a NULL in the list: x NOT IN (…, NULL) is never true, so one unmatched March transaction empties the result.
SELECT account_id, account_type
FROM accounts
WHERE account_id NOT IN (
    SELECT account_id FROM transactions
    WHERE posted_at >= '2025-03-01' AND posted_at < '2025-04-01'
);
