-- MAX(status) is the alphabetically last status the loan ever had, not the status of its latest change.
SELECT loan_id, MAX(status) AS status, MAX(changed_at) AS status_since
FROM loan_status_changes
WHERE changed_at < '2025-01-01'
GROUP BY loan_id;
