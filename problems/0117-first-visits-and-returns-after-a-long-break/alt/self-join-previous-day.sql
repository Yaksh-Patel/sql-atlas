-- No window function: joins each visit day in the report to all of that patient's earlier days and takes the latest of them as the previous one.
WITH visit_days AS (
    SELECT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
    GROUP BY patient_id, scheduled_at::date
),
with_previous AS (
    SELECT d.patient_id, d.visit_day, MAX(p.visit_day) AS previous_day
    FROM visit_days d
    LEFT JOIN visit_days p
           ON p.patient_id = d.patient_id
          AND p.visit_day < d.visit_day
    WHERE d.visit_day BETWEEN DATE '2025-01-06' AND DATE '2025-03-30'
    GROUP BY d.patient_id, d.visit_day
)
SELECT date_trunc('week', visit_day)::date AS week_start,
       COUNT(*) FILTER (WHERE previous_day IS NULL)              AS first_visits,
       COUNT(*) FILTER (WHERE previous_day <= visit_day - 180)   AS returns,
       COUNT(*) FILTER (WHERE previous_day > visit_day - 180)    AS regular_visits
FROM with_previous
GROUP BY 1
ORDER BY 1;
