-- DISTINCT ON keeps the first row of each loan in the ORDER BY, so the ORDER BY carries the whole rule.
SELECT DISTINCT ON (loan_id)
       loan_id, status, changed_at AS status_since
FROM loan_status_changes
WHERE changed_at < '2025-01-01'
ORDER BY loan_id, changed_at DESC, change_id DESC;
