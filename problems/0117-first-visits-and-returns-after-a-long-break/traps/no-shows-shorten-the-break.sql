-- Counts only completed visits but looks back over every booking, so a no-show during a break hides the return.
WITH booked_days AS (
    SELECT patient_id, scheduled_at::date AS visit_day, bool_or(status = 'completed') AS seen
    FROM appointments
    GROUP BY patient_id, scheduled_at::date
),
gaps AS (
    SELECT visit_day, seen,
           visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS days_since
    FROM booked_days
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE days_since IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE days_since >= 180)  AS returns,
       COUNT(*) FILTER (WHERE days_since < 180)   AS regular_visits
FROM gaps
WHERE seen
  AND visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
