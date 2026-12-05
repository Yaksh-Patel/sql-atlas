-- lower() without trim(): an email with a stray leading or trailing space still counts as a different person.
SELECT clinic_id,
       COUNT(DISTINCT lower(email)) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
