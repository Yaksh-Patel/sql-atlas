-- Counts distinct raw emails: no cleaning at all, so every variant spelling is a new patient.
SELECT clinic_id,
       COUNT(DISTINCT email) + COUNT(*) FILTER (WHERE email IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
