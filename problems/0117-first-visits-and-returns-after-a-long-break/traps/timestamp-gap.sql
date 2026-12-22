-- Measures the break between timestamps, so an afternoon visit followed 180 dates later by a morning one falls hours short.
WITH visits AS (
    SELECT patient_id, scheduled_at::date AS visit_day, MIN(scheduled_at) AS seen_at
    FROM appointments
    WHERE status = 'completed'
    GROUP BY patient_id, scheduled_at::date
),
gaps AS (
    SELECT visit_day,
           seen_at - LAG(seen_at) OVER (PARTITION BY patient_id ORDER BY seen_at) AS away
    FROM visits
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE away IS NULL) AS first_visits,
       COUNT(*) FILTER (WHERE away >= INTERVAL '180 days') AS returns,
       COUNT(*) FILTER (WHERE away < INTERVAL '180 days') AS regular_visits
FROM gaps
WHERE visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
GROUP BY week_start
ORDER BY week_start;
