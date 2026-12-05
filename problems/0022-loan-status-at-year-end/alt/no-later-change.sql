-- Keep a change when no other change of the same loan before 2025 comes after it (later time, or same time and higher id).
SELECT c.loan_id, c.status, c.changed_at AS status_since
FROM loan_status_changes AS c
WHERE c.changed_at < '2025-01-01'
  AND NOT EXISTS (
      SELECT 1
      FROM loan_status_changes AS later
      WHERE later.loan_id = c.loan_id
        AND later.changed_at < '2025-01-01'
        AND (later.changed_at > c.changed_at
             OR (later.changed_at = c.changed_at AND later.change_id > c.change_id))
  );
