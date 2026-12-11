-- Keys a no-email record by its registration time: two such records at the same moment merge into one patient.
SELECT clinic_id,
       COUNT(DISTINCT COALESCE(lower(trim(email)), registered_at::text)) AS patients
FROM patients GROUP BY clinic_id;
