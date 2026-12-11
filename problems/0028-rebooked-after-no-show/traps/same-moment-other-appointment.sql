-- Uses >= and only excludes the no-show's own row, so another appointment at the very same moment counts as the rebooking.
WITH follow_ups AS (
    SELECT m.appointment_id AS missed_appointment_id, m.patient_id, m.provider_id,
           f.appointment_id AS rebooked_appointment_id,
           f.scheduled_at::date - m.scheduled_at::date AS days_later,
           ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at, f.appointment_id) AS rn
    FROM appointments m
    JOIN appointments f
      ON f.patient_id = m.patient_id
     AND f.provider_id = m.provider_id
     AND f.status <> 'cancelled'
     AND f.appointment_id <> m.appointment_id
     AND f.scheduled_at >= m.scheduled_at
     AND f.scheduled_at::date <= m.scheduled_at::date + 14
    WHERE m.status = 'no_show'
)
SELECT missed_appointment_id, patient_id, provider_id, rebooked_appointment_id, days_later
FROM follow_ups WHERE rn = 1;
