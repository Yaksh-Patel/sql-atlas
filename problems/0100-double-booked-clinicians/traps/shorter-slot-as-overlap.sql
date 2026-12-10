-- Finds the right pairs but reports the shorter slot's length as the overlap, which is only true when one slot lies inside the other.
WITH slots AS (
    SELECT appointment_id, provider_id, duration_min,
           scheduled_at AS starts_at,
           scheduled_at + duration_min * interval '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
)
SELECT a.provider_id,
       a.appointment_id,
       b.appointment_id AS other_appointment_id,
       LEAST(a.duration_min, b.duration_min) AS overlap_minutes
FROM slots a
JOIN slots b
  ON b.provider_id = a.provider_id
 AND a.appointment_id < b.appointment_id
 AND a.starts_at < b.ends_at
 AND b.starts_at < a.ends_at
ORDER BY a.provider_id, a.appointment_id, other_appointment_id;
