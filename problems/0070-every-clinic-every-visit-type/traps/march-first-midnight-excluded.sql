-- March starts strictly after 00:00 on 1 March, so a visit at exactly that moment is left out.
SELECT c.clinic_id, v.visit_type AS visit_type, COUNT(a.appointment_id) AS completed_visits
FROM clinics c CROSS JOIN visit_types v
LEFT JOIN appointments a ON a.clinic_id = c.clinic_id AND a.visit_type = v.visit_type AND a.status = 'completed' AND a.scheduled_at > '2025-03-01' AND a.scheduled_at < '2025-04-01'
WHERE v.is_active
GROUP BY c.clinic_id, v.visit_type;
