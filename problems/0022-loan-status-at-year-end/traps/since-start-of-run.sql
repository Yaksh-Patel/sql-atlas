-- Takes status_since from the start of the unbroken run of the current status ("active since"), not from the latest change that recorded it again.
WITH upto AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) AS rn,
           LAG(status) OVER (PARTITION BY loan_id ORDER BY changed_at, change_id) AS prev_status
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
),
cur AS (
    SELECT loan_id, status FROM upto WHERE rn = 1
),
starts AS (
    SELECT loan_id, status, changed_at, change_id
    FROM upto
    WHERE prev_status IS DISTINCT FROM status
)
SELECT DISTINCT ON (c.loan_id) c.loan_id, c.status, s.changed_at AS status_since
FROM cur c
JOIN starts s ON s.loan_id = c.loan_id
ORDER BY c.loan_id, s.changed_at DESC, s.change_id DESC;
