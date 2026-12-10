-- Builds the grid and counts each cell with a correlated subquery; COUNT over no rows is already 0.
SELECT c.clinic_id,
       v.visit_type,
       (SELECT COUNT(*)
        FROM appointments a
        WHERE a.clinic_id = c.clinic_id
          AND a.visit_type = v.visit_type
          AND a.status = 'completed'
          AND a.scheduled_at >= '2025-03-01'
          AND a.scheduled_at <  '2025-04-01') AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
WHERE v.is_active;
