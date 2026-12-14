-- Measures the gap between timestamps, not dates: 08:00 on 1 March to 18:45 on 31 March is more than 30 days of hours, though it is 30 calendar days.
WITH visits AS (
    SELECT patient_id,
           scheduled_at
             - LAG(scheduled_at) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS gap
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap) <= INTERVAL '30 days';
