-- Counts March's completed visits per clinic and type first, then LEFT JOINs the counts onto the grid and turns a missing count into 0 with COALESCE.
WITH march AS (
    SELECT clinic_id, visit_type, COUNT(*) AS visits
    FROM appointments
    WHERE status = 'completed'
      AND scheduled_at >= '2025-03-01'
      AND scheduled_at <  '2025-04-01'
    GROUP BY clinic_id, visit_type
)
SELECT c.clinic_id,
       v.visit_type,
       COALESCE(m.visits, 0) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN march m
       ON m.clinic_id = c.clinic_id
      AND m.visit_type = v.visit_type
WHERE v.is_active;
