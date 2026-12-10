-- Uses the SQL OVERLAPS operator, which treats each period as half-open (start included, end not), so slots that only touch don't count.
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
 AND b.appointment_id > a.appointment_id
WHERE a.status <> 'cancelled'
  AND b.status <> 'cancelled'
  AND (a.scheduled_at, a.duration_min * interval '1 minute')
      OVERLAPS (b.scheduled_at, b.duration_min * interval '1 minute')
ORDER BY 1, 2, 3;
