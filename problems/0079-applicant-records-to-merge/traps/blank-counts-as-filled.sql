-- Counts a field as filled whenever it is NOT NULL, so an empty or all-spaces phone, CV link or portfolio link counts the same as a real one.
WITH cleaned AS (
    SELECT applicant_id,
           created_at,
           NULLIF(LOWER(TRIM(email)), '') AS email_key,
           (phone IS NOT NULL)::int
         + (cv_url IS NOT NULL)::int
         + (portfolio_url IS NOT NULL)::int AS filled
    FROM applicants
),
ranked AS (
    SELECT applicant_id,
           FIRST_VALUE(applicant_id) OVER w AS kept_id,
           ROW_NUMBER() OVER w AS rn
    FROM cleaned
    WHERE email_key IS NOT NULL
    WINDOW w AS (PARTITION BY email_key
                 ORDER BY filled DESC, created_at, applicant_id)
)
SELECT applicant_id AS removed_id,
       kept_id
FROM ranked
WHERE rn > 1
ORDER BY removed_id;
