-- No window function: keeps patients with at least two visits for whom no visit day, other than their last, is followed by 30 days with no visit.
WITH visits AS (
    SELECT patient_id, scheduled_at::date AS visit_day
    FROM appointments
    WHERE status = 'completed'
),
last_visits AS (
    SELECT patient_id, MAX(visit_day) AS last_day
    FROM visits
    GROUP BY patient_id
)
SELECT v.patient_id,
       COUNT(*) AS visits
FROM visits v
GROUP BY v.patient_id
HAVING COUNT(*) >= 2
   AND NOT EXISTS (
       SELECT 1
       FROM visits a
       JOIN last_visits l ON l.patient_id = a.patient_id
       WHERE a.patient_id = v.patient_id
         AND a.visit_day < l.last_day
         AND NOT EXISTS (
             SELECT 1
             FROM visits b
             WHERE b.patient_id = a.patient_id
               AND b.visit_day > a.visit_day
               AND b.visit_day <= a.visit_day + 30
         )
   );
