SELECT clinic_id,
       COUNT(DISTINCT lower(trim(email))) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
