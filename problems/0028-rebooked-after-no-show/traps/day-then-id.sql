-- Picks the first follow-up by calendar date then id: two slots on one day go by id, not time.
WITH follow_ups AS (
    SELECT m.appointment_id AS missed_appointment_id, m.patient_id, m.provider_id,
           f.appointment_id AS rebooked_appointment_id,
           f.scheduled_at::date - m.scheduled_at::date AS days_later,
           ROW_NUMBER() OVER (PARTITION BY m.appointment_id ORDER BY f.scheduled_at::date, f.appointment_id) AS rn
    FROM appointments m
    JOIN appointments f
      ON f.patient_id = m.patient_id AND f.provider_id = m.provider_id
     AND f.status <> 'cancelled' AND f.scheduled_at > m.scheduled_at AND f.scheduled_at::date <= m.scheduled_at::date + 14
    WHERE m.status = 'no_show'
)
SELECT missed_appointment_id, patient_id, provider_id, rebooked_appointment_id, days_later
FROM follow_ups WHERE rn = 1;
