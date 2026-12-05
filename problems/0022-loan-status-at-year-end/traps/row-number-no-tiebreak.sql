-- ROW_NUMBER ordered by changed_at alone: on a tie it picks either change, whichever the sort happens to put first.
WITH ranked AS (
    SELECT loan_id, status, changed_at,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC) AS rn
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
)
SELECT loan_id, status, changed_at AS status_since
FROM ranked
WHERE rn = 1;
