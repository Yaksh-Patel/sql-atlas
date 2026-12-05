-- COUNT(DISTINCT …) skips NULLs, so records with no email are not counted at all.
SELECT clinic_id,
       COUNT(DISTINCT lower(trim(email))) AS patients
FROM patients
GROUP BY clinic_id;
