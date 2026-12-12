SELECT clinic_id,
       COUNT(DISTINCT NULLIF(lower(trim(email)), ''))
         + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL) AS patients
FROM patients
GROUP BY clinic_id;
