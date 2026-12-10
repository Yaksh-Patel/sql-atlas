-- Filters cancelled appointments on one side of the self-join only, so a live slot still clashes with a cancelled one that has the higher id.
SELECT a.provider_id,
       a.appointment_id,
       b.appointment_id AS other_appointment_id,
       (EXTRACT(EPOCH FROM
            LEAST(a.scheduled_at + a.duration_min * interval '1 minute',
                  b.scheduled_at + b.duration_min * interval '1 minute')
          - GREATEST(a.scheduled_at, b.scheduled_at)) / 60)::int AS overlap_minutes
FROM appointments a
JOIN appointments b
  ON b.provider_id = a.provider_id
 AND a.appointment_id < b.appointment_id
 AND a.scheduled_at < b.scheduled_at + b.duration_min * interval '1 minute'
 AND b.scheduled_at < a.scheduled_at + a.duration_min * interval '1 minute'
WHERE a.status <> 'cancelled'
ORDER BY a.provider_id, a.appointment_id, other_appointment_id;
