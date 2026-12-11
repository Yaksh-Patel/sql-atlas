-- Orders by the calendar day and then change_id: two changes on one day at different times go by id, not time.
WITH ranked AS (
    SELECT loan_id, status, changed_at,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at::date DESC, change_id DESC) AS rn
    FROM loan_status_changes
    WHERE changed_at < '2025-01-01'
)
SELECT loan_id, status, changed_at AS status_since
FROM ranked WHERE rn = 1;
