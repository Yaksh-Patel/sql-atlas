-- COUNT(*) after the LEFT JOIN: an empty cell still has one row (with NULL appointment columns), so it shows 1 instead of 0.
SELECT c.clinic_id,
       v.visit_type,
       COUNT(*) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id
      AND a.visit_type = v.visit_type
      AND a.status = 'completed'
      AND a.scheduled_at >= '2025-03-01'
      AND a.scheduled_at <  '2025-04-01'
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
