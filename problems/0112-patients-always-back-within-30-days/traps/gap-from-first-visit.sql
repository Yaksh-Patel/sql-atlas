-- Measures every visit from the patient's first visit, not the one before it, so visits 20 days apart fail once they are more than 30 days from the first.
WITH visits AS (
    SELECT patient_id,
           scheduled_at::date
             - MIN(scheduled_at::date) OVER (PARTITION BY patient_id) AS days_since_first
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(days_since_first) <= 30;
