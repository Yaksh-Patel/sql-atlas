-- Allows a calendar month instead of 30 days: 15 January to 15 February (31 days) passes, while 31 January to 2 March (30 days) fails.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date AS visit_day,
           LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at) AS prev_day
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND bool_and(prev_day IS NULL OR visit_day <= prev_day + INTERVAL '1 month');
