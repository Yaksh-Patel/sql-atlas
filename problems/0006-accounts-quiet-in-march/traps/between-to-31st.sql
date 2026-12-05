-- BETWEEN '2025-03-01' AND '2025-03-31' stops at midnight at the start of 31 March, so activity later that day is missed.
SELECT a.account_id, a.account_type
FROM accounts AS a
WHERE NOT EXISTS (
    SELECT 1 FROM transactions AS t
    WHERE t.account_id = a.account_id
      AND t.posted_at BETWEEN '2025-03-01' AND '2025-03-31'
);
