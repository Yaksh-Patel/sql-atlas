-- LEFT JOIN anti-join: the March condition sits in ON, so accounts without a March match keep a row of NULLs.
SELECT a.account_id, a.account_type
FROM accounts AS a
LEFT JOIN transactions AS t
       ON t.account_id = a.account_id
      AND t.posted_at >= '2025-03-01'
      AND t.posted_at <  '2025-04-01'
WHERE t.txn_id IS NULL;
