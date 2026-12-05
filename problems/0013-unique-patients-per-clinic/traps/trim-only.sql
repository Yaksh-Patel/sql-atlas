-- trim() without lower(): the same address typed with different capitals counts twice.
SELECT clinic_id,
       COUNT(DISTINCT trim(email)) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
