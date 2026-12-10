-- Builds the grid but INNER JOINs the appointments: a cell with no completed March visit has nothing to join, so its row is dropped.
SELECT c.clinic_id,
       v.visit_type,
       COUNT(a.appointment_id) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
JOIN appointments a
  ON a.clinic_id = c.clinic_id
 AND a.visit_type = v.visit_type
 AND a.status = 'completed'
 AND a.scheduled_at >= '2025-03-01'
 AND a.scheduled_at <  '2025-04-01'
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
