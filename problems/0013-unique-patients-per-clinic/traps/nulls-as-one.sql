-- Replaces a missing email with '' before counting, which merges every no-email record into one patient.
SELECT clinic_id,
       COUNT(DISTINCT COALESCE(lower(trim(email)), '')) AS patients
FROM patients
GROUP BY clinic_id;
