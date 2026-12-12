-- Treats only NULL as no email: every empty or all-spaces email at a clinic cleans to '' and merges into one patient.
SELECT clinic_id,
       COUNT(DISTINCT lower(trim(email))) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
