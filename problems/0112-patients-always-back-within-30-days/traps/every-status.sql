-- Treats every appointment as a visit: a no-show can bridge a long gap between two real visits, and a cancellation can count as a second visit.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days
    FROM appointments
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30;
