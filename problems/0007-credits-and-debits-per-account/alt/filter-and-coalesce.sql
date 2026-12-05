-- FILTER picks the rows for each sum; COALESCE turns the sum over no rows (NULL) into 0, in the net too.
SELECT account_id,
       COALESCE(SUM(amount) FILTER (WHERE direction = 'credit'), 0) AS total_credits,
       COALESCE(SUM(amount) FILTER (WHERE direction = 'debit'), 0)  AS total_debits,
       COALESCE(SUM(amount) FILTER (WHERE direction = 'credit'), 0)
         - COALESCE(SUM(amount) FILTER (WHERE direction = 'debit'), 0) AS net_flow
FROM transactions
WHERE account_id IS NOT NULL
GROUP BY account_id;
