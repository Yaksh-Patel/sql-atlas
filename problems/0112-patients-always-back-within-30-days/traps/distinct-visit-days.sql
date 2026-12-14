-- Reduces visits to distinct days before LAG: the gaps survive, but two visits on one day become one, so the count is short and a patient whose two visits share a day drops out.
WITH visit_days AS (
    SELECT DISTINCT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
),
visits AS (
    SELECT patient_id,
           visit_day - LAG(visit_day) OVER (PARTITION BY patient_id ORDER BY visit_day) AS gap_days
    FROM visit_days
)
SELECT patient_id,
       COUNT(*) AS visits
FROM visits
GROUP BY patient_id
HAVING COUNT(*) >= 2
   AND MAX(gap_days) <= 30;
