-- Treats only appointments booked for the same start time as double-booked, missing slots that overlap part of the way.
SELECT a.provider_id,
       a.appointment_id,
       b.appointment_id AS other_appointment_id,
       LEAST(a.duration_min, b.duration_min) AS overlap_minutes
FROM appointments a
JOIN appointments b
  ON b.provider_id = a.provider_id
 AND a.appointment_id < b.appointment_id
 AND a.scheduled_at = b.scheduled_at
WHERE a.status <> 'cancelled'
  AND b.status <> 'cancelled'
ORDER BY a.provider_id, a.appointment_id, other_appointment_id;
