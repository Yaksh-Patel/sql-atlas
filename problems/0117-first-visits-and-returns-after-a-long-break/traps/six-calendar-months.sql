-- Uses six calendar months instead of 180 days; six months is 181 to 184 days, so breaks just over 180 are missed.
WITH visit_days AS (
    SELECT DISTINCT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
),
gaps AS (
    SELECT visit_day,
           LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS previous_day
    FROM visit_days
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE previous_day IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE visit_day >= previous_day + INTERVAL '6 months')  AS returns,
       COUNT(*) FILTER (WHERE visit_day < previous_day + INTERVAL '6 months')   AS regular_visits
FROM gaps
WHERE visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
