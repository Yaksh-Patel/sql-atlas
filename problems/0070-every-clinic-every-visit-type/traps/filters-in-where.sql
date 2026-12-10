-- Puts the status and month filters in WHERE after the LEFT JOIN: an empty cell's NULL scheduled_at fails them, so its row (and its 0) is thrown away.
SELECT c.clinic_id,
       v.visit_type,
       COUNT(a.appointment_id) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id
      AND a.visit_type = v.visit_type
WHERE v.is_active
  AND a.status = 'completed'
  AND a.scheduled_at >= '2025-03-01'
  AND a.scheduled_at <  '2025-04-01'
GROUP BY c.clinic_id, v.visit_type;
