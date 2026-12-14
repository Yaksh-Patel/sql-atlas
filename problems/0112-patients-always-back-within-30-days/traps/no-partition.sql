-- No PARTITION BY: the previous visit is whoever was seen last, usually another patient, so long gaps hide behind other patients' visits.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (ORDER BY scheduled_at) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30;
