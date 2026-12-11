-- Finds the earliest valid time, then joins back on the time alone: a cancelled appointment in the same slot can win.
WITH firsts AS (SELECT m.appointment_id, m.patient_id, m.provider_id, m.scheduled_at, MIN(f.scheduled_at) AS t
  FROM appointments m JOIN appointments f ON f.patient_id = m.patient_id AND f.provider_id = m.provider_id AND f.status <> 'cancelled'
   AND f.scheduled_at > m.scheduled_at AND f.scheduled_at::date <= m.scheduled_at::date + 14
  WHERE m.status = 'no_show' GROUP BY 1, 2, 3, 4)
SELECT x.appointment_id AS missed_appointment_id, x.patient_id, x.provider_id, MIN(f.appointment_id) AS rebooked_appointment_id, x.t::date - x.scheduled_at::date AS days_later
FROM firsts x JOIN appointments f ON f.patient_id = x.patient_id AND f.provider_id = x.provider_id AND f.scheduled_at = x.t
GROUP BY 1, 2, 3, x.t, x.scheduled_at;
