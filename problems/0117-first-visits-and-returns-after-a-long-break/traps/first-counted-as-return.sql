-- Treats having no previous visit as an endless break, so a first visit is also counted as a return.
WITH visit_days AS (
    SELECT DISTINCT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
),
gaps AS (
    SELECT visit_day,
           visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS days_since
    FROM visit_days
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE days_since IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE COALESCE(days_since, 9999) >= 180) AS returns,
       COUNT(*) FILTER (WHERE days_since < 180)   AS regular_visits
FROM gaps
WHERE visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
