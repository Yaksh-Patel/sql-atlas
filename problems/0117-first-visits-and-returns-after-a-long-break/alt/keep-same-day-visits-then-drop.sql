-- Looks back over every visit rather than every day: a second visit on the same date has a gap of 0 and is dropped, so one row per patient and day is left.
WITH gaps AS (
    SELECT scheduled_at::date AS visit_day,
           scheduled_at::date
             - LAG(scheduled_at::date) OVER (PARTITION BY patient_id ORDER BY scheduled_at, appointment_id) AS days_since
    FROM appointments
    WHERE status = 'completed'
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       SUM(CASE WHEN days_since IS NULL THEN 1 ELSE 0 END) AS first_visits,
       SUM(CASE WHEN days_since >= 180 THEN 1 ELSE 0 END)  AS returns,
       SUM(CASE WHEN days_since < 180 THEN 1 ELSE 0 END)   AS regular_visits
FROM gaps
WHERE visit_day >= '2025-01-06'
  AND visit_day < '2025-03-31'
  AND (days_since IS NULL OR days_since > 0)
GROUP BY 1
ORDER BY 1;
