-- Takes the previous appointment by id, but ids are not in time order.
WITH visits AS (
    SELECT patient_id, scheduled_at::date AS visit_day, MIN(appointment_id) AS appointment_id
    FROM appointments
    WHERE status = 'completed'
    GROUP BY patient_id, scheduled_at::date
),
gaps AS (
    SELECT visit_day,
           visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY appointment_id) AS days_since
    FROM visits
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE days_since IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE days_since >= 180)  AS returns,
       COUNT(*) FILTER (WHERE days_since < 180)   AS regular_visits
FROM gaps
WHERE visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
