-- Picks each loan's latest change overall and only then drops 2025: a loan changed in 2025 vanishes instead of showing its 2024 status.
WITH ranked AS (
    SELECT loan_id, status, changed_at,
           ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) AS rn
    FROM loan_status_changes
)
SELECT loan_id, status, changed_at AS status_since
FROM ranked
WHERE rn = 1 AND changed_at < '2025-01-01';
