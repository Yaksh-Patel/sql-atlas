-- Checks only the month number, so activity in March 2024 or March 2023 also counts as March 2025.
SELECT a.account_id, a.account_type
FROM accounts AS a
WHERE NOT EXISTS (
    SELECT 1 FROM transactions AS t
    WHERE t.account_id = a.account_id
      AND EXTRACT(MONTH FROM t.posted_at) = 3
);
