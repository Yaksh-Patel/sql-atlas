-- Picks one survivor per email with DISTINCT ON and the survivor rule as its ORDER BY, then joins every other record with the same email to it.
WITH cleaned AS (
    SELECT applicant_id,
           created_at,
           NULLIF(LOWER(TRIM(email)), '') AS email_key,
           CASE WHEN TRIM(phone) <> '' THEN 1 ELSE 0 END
         + CASE WHEN TRIM(cv_url) <> '' THEN 1 ELSE 0 END
         + CASE WHEN TRIM(portfolio_url) <> '' THEN 1 ELSE 0 END AS filled
    FROM applicants
),
survivors AS (
    SELECT DISTINCT ON (email_key) email_key, applicant_id AS kept_id
    FROM cleaned
    WHERE email_key IS NOT NULL
    ORDER BY email_key, filled DESC, created_at, applicant_id
)
SELECT c.applicant_id AS removed_id,
       s.kept_id
FROM cleaned c
JOIN survivors s ON s.email_key = c.email_key
WHERE c.applicant_id <> s.kept_id
ORDER BY removed_id;
