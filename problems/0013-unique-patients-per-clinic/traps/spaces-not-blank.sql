-- Counts an empty email as no email but not one that is only spaces: those trim to '' and merge into one patient.
SELECT clinic_id,
       COUNT(DISTINCT lower(trim(NULLIF(email, '')))) + COUNT(*) FILTER (WHERE NULLIF(email, '') IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
