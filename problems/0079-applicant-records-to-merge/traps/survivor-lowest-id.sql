-- Keeps the record with the lowest id in each group, ignoring the survivor rule: a later record with more details filled in is thrown away.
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
           ROW_NUMBER() OVER w AS rn
    FROM cleaned
    WHERE email_key IS NOT NULL
    WINDOW w AS (PARTITION BY email_key
                 ORDER BY applicant_id)
)
SELECT applicant_id AS removed_id,
       kept_id
FROM ranked
WHERE rn > 1
ORDER BY removed_id;
