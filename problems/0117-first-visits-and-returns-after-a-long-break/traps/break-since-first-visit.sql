-- Measures from the patient's first visit instead of the previous one, so a steady patient turns into a return after 180 days.
WITH visit_days AS (
    SELECT DISTINCT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
),
gaps AS (
    SELECT visit_day,
           NULLIF(visit_day - MIN(visit_day) OVER (PARTITION BY patient_id), 0) AS days_since
    FROM visit_days
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE days_since IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE days_since >= 180)  AS returns,
       COUNT(*) FILTER (WHERE days_since < 180)   AS regular_visits
FROM gaps
WHERE visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
