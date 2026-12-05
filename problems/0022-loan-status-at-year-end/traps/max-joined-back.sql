-- Finds each loan's latest changed_at and joins back to it: when two changes share that time, the loan comes back twice.
WITH latest AS (
    SELECT loan_id, MAX(changed_at) AS last_change
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
    GROUP BY loan_id
)
SELECT c.loan_id, c.status, c.changed_at AS status_since
FROM loan_status_changes AS c
JOIN latest AS l ON l.loan_id = c.loan_id AND l.last_change = c.changed_at;
