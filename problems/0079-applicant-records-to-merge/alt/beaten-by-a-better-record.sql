-- Compares the survivor rule as a row value: a record is removed when another record with its email beats it, and the record that nothing beats is the one it merges into.
WITH cleaned AS (
    SELECT applicant_id,
           created_at,
           NULLIF(LOWER(TRIM(email)), '') AS email_key,
           (COALESCE(TRIM(phone), '') <> '')::int
         + (COALESCE(TRIM(cv_url), '') <> '')::int
         + (COALESCE(TRIM(portfolio_url), '') <> '')::int AS filled
    FROM applicants
),
survivors AS (
    SELECT c.email_key, c.applicant_id AS kept_id
    FROM cleaned c
    WHERE c.email_key IS NOT NULL
      AND NOT EXISTS (
          SELECT 1
          FROM cleaned b
          WHERE b.email_key = c.email_key
            AND (-b.filled, b.created_at, b.applicant_id) < (-c.filled, c.created_at, c.applicant_id)
      )
)
SELECT c.applicant_id AS removed_id,
       s.kept_id
FROM cleaned c
JOIN survivors s ON s.email_key = c.email_key
WHERE c.applicant_id <> s.kept_id
ORDER BY removed_id;
