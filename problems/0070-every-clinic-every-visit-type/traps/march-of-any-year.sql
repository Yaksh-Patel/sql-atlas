-- Picks March by month number alone, so a completed visit in March 2024 or March 2026 is counted too.
SELECT c.clinic_id,
       v.visit_type,
       COUNT(a.appointment_id) AS completed_visits
FROM clinics c
CROSS JOIN visit_types v
LEFT JOIN appointments a
       ON a.clinic_id = c.clinic_id
      AND a.visit_type = v.visit_type
      AND a.status = 'completed'
      AND EXTRACT(MONTH FROM a.scheduled_at) = 3
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
