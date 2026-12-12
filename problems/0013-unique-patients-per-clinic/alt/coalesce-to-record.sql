-- Give each record with no email (NULL, empty or only spaces) a key of its own (its patient_id), then count distinct keys.
SELECT clinic_id,
       COUNT(DISTINCT COALESCE(NULLIF(lower(trim(email)), ''), 'no email #' || patient_id)) AS patients
FROM patients
GROUP BY clinic_id;
