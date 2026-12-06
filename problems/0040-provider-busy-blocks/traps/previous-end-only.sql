-- Compares each slot with the previous slot's end (LAG) instead of the latest end so far, so a long session is forgotten once a shorter slot inside it ends.
WITH slots AS (
    SELECT appointment_id, provider_id, scheduled_at AS starts_at,
           scheduled_at + duration_min * INTERVAL '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
),
flagged AS (
    SELECT appointment_id, provider_id, starts_at, ends_at,
           CASE WHEN starts_at <= LAG(ends_at) OVER (PARTITION BY provider_id, starts_at::date
                                                     ORDER BY starts_at, appointment_id)
                THEN 0 ELSE 1 END AS new_block
    FROM slots
),
numbered AS (
    SELECT provider_id, starts_at, ends_at,
           SUM(new_block) OVER (PARTITION BY provider_id, starts_at::date ORDER BY starts_at, appointment_id) AS block_no
    FROM flagged
),
blocks AS (
    SELECT provider_id, starts_at::date AS day,
           (EXTRACT(EPOCH FROM MAX(ends_at) - MIN(starts_at)) / 60)::int AS block_minutes
    FROM numbered
    GROUP BY provider_id, starts_at::date, block_no
)
SELECT provider_id, day, COUNT(*) AS busy_blocks, SUM(block_minutes) AS busy_minutes,
       MAX(block_minutes) AS longest_block_minutes
FROM blocks
GROUP BY provider_id, day
ORDER BY provider_id, day;
