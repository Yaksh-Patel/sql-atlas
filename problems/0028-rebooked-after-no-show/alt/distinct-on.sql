-- DISTINCT ON keeps the first row per missed appointment in the ORDER BY order: the earliest follow-up, lowest id on a tie.
SELECT DISTINCT ON (m.appointment_id)
       m.appointment_id AS missed_appointment_id,
       m.patient_id,
       m.provider_id,
       f.appointment_id AS rebooked_appointment_id,
       f.scheduled_at::date - m.scheduled_at::date AS days_later
FROM appointments m
JOIN appointments f
  ON f.patient_id = m.patient_id
 AND f.provider_id = m.provider_id
 AND f.status <> 'cancelled'
 AND f.scheduled_at > m.scheduled_at
 AND f.scheduled_at < m.scheduled_at::date + 15
WHERE m.status = 'no_show'
ORDER BY m.appointment_id, f.scheduled_at, f.appointment_id;
