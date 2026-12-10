-- Filters in WHERE but lets unmatched rows through with IS NULL: a cell whose appointments were all cancelled or in another month matched something, fails the filter, and disappears.
SELECT c.clinic_id,
       v.visit_type,
       COUNT(a.appointment_id) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id
      AND a.visit_type = v.visit_type
WHERE v.is_active
  AND (a.appointment_id IS NULL
       OR (a.status = 'completed'
           AND a.scheduled_at >= '2025-03-01'
           AND a.scheduled_at <  '2025-04-01'))
GROUP BY c.clinic_id, v.visit_type;
