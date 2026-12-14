-- Looks forward with LEAD instead of back with LAG, and tests every gap with bool_and; the last visit has no next one, so its NULL gap is let through explicitly.
WITH visits AS (
    SELECT patient_id,
           LEAD(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at, appointment_id)
             - scheduled_at::date AS days_to_next
    FROM appointments
    WHERE status = 'completed'
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND bool_and(days_to_next IS NULL OR days_to_next <= 30);
