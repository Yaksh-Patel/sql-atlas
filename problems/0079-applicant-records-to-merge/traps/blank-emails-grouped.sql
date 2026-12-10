-- Normalises the email but never sets the missing ones aside: PARTITION BY puts every NULL email in one group and every blank one in another, so strangers with no email are merged.
WITH cleaned AS (
    SELECT applicant_id,
           created_at,
           LOWER(TRIM(email)) AS email_key,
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
    WINDOW w AS (PARTITION BY email_key
                 ORDER BY filled DESC, created_at, applicant_id)
)
SELECT applicant_id AS removed_id,
       kept_id
FROM ranked
WHERE rn > 1
ORDER BY removed_id;
