-- Orders each patient's visits by appointment_id, which doesn't follow time, so the "previous" visit can be a later one and the gaps come out wrong.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY appointment_id) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30;
