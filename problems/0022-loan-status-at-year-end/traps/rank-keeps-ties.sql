-- RANK() gives tied changes the same rank, so both are kept and the loan appears twice.
WITH ranked AS (
    SELECT loan_id, status, changed_at,
           RANK() OVER (PARTITION BY loan_id ORDER BY changed_at DESC) AS rnk
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
)
SELECT loan_id, status, changed_at AS status_since
FROM ranked
WHERE rnk = 1;
