-- A LATERAL subquery fetches the single earliest follow-up for each no-show; the inner join drops no-shows without one.
SELECT m.appointment_id AS missed_appointment_id,
       m.patient_id,
       m.provider_id,
       f.appointment_id AS rebooked_appointment_id,
       f.scheduled_at::date - m.scheduled_at::date AS days_later
FROM appointments m
CROSS JOIN LATERAL (
    SELECT a.appointment_id, a.scheduled_at
    FROM appointments a
    WHERE a.patient_id = m.patient_id
      AND a.provider_id = m.provider_id
      AND a.status IN ('completed', 'no_show', 'scheduled')
      AND a.scheduled_at > m.scheduled_at
      AND a.scheduled_at::date - m.scheduled_at::date <= 14
    ORDER BY a.scheduled_at, a.appointment_id
    LIMIT 1
) f
WHERE m.status = 'no_show';
