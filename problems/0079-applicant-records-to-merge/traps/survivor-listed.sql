-- Keeps every record whose email appears more than once, the survivor included, so each duplicate group adds a row that merges a record into itself.
WITH cleaned AS (
    SELECT applicant_id,
           created_at,
           NULLIF(LOWER(TRIM(email)), '') AS email_key,
           (NULLIF(TRIM(phone), '') IS NOT NULL)::int
         + (NULLIF(TRIM(cv_url), '') IS NOT NULL)::int
         + (NULLIF(TRIM(portfolio_url), '') IS NOT NULL)::int AS filled
    FROM applicants
),
ranked AS (
    SELECT applicant_id,
           FIRST_VALUE(applicant_id) OVER w AS kept_id,
           COUNT(*) OVER (PARTITION BY email_key) AS group_size
    FROM cleaned
    WHERE email_key IS NOT NULL
    WINDOW w AS (PARTITION BY email_key
                 ORDER BY filled DESC, created_at, applicant_id)
)
SELECT applicant_id AS removed_id,
       kept_id
FROM ranked
WHERE group_size > 1
ORDER BY removed_id;
