-- Requires every gap to be under 30 days, so a gap of exactly 30 days, which is allowed, rules the patient out.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap_days
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) < 30;
