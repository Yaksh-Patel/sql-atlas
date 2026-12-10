-- Groups the appointments alone: only cells that had a completed March visit appear, so the zero rows are missing.
SELECT a.clinic_id,
       a.visit_type,
       COUNT(*) AS completed_visits
FROM appointments a
JOIN visit_types v ON v.visit_type = a.visit_type
WHERE v.is_active
  AND a.status = 'completed'
  AND a.scheduled_at >= '2025-03-01'
  AND a.scheduled_at <  '2025-04-01'
GROUP BY a.clinic_id, a.visit_type;
