-- Give each record with no email a key of its own (its patient_id), then count distinct keys.
SELECT clinic_id,
       COUNT(DISTINCT COALESCE(lower(trim(email)), 'no email #' || patient_id)) AS patients
FROM patients
GROUP BY clinic_id;
