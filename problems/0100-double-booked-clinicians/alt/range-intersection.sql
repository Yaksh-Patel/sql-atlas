-- Turns each slot into a tsrange ('[)' by default), joins on the && overlap operator, and measures the intersection range a * b.
WITH slots AS (
    SELECT appointment_id, provider_id,
           tsrange(scheduled_at, scheduled_at + duration_min * interval '1 minute') AS slot
    FROM appointments
    WHERE status IN ('scheduled', 'completed', 'no_show')
)
SELECT a.provider_id,
       a.appointment_id,
       b.appointment_id AS other_appointment_id,
       (EXTRACT(EPOCH FROM upper(a.slot * b.slot) - lower(a.slot * b.slot)) / 60)::int AS overlap_minutes
FROM slots a
JOIN slots b ON b.provider_id = a.provider_id
            AND b.appointment_id > a.appointment_id
            AND a.slot && b.slot
ORDER BY a.provider_id, a.appointment_id, b.appointment_id;
