-- Deduplicate (clinic, normalised email) pairs in a subquery, keeping no-email records (NULL or blank) apart by patient_id, then count rows.
SELECT clinic_id, COUNT(*) AS patients
FROM (
    SELECT DISTINCT clinic_id,
           NULLIF(lower(trim(email)), '') AS clean_email,
           CASE WHEN NULLIF(trim(email), '') IS NULL THEN patient_id END AS no_email_record
    FROM patients
) AS people
GROUP BY clinic_id;
