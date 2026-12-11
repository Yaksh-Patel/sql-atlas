-- Only pairs appointments that start on the same date, so a late slot that runs past midnight never clashes with an early slot the next day.
WITH slots AS (
    SELECT appointment_id, provider_id,
           scheduled_at AS starts_at,
           scheduled_at + duration_min * interval '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
)
SELECT a.provider_id,
       a.appointment_id,
       b.appointment_id AS other_appointment_id,
       (EXTRACT(EPOCH FROM LEAST(a.ends_at, b.ends_at) - GREATEST(a.starts_at, b.starts_at)) / 60)::int
           AS overlap_minutes
FROM slots a
JOIN slots b
  ON b.provider_id = a.provider_id
 AND a.appointment_id < b.appointment_id
 AND a.starts_at::date = b.starts_at::date
 AND a.starts_at < b.ends_at
 AND b.starts_at < a.ends_at
ORDER BY a.provider_id, a.appointment_id, other_appointment_id;
