-- Merges the blocks correctly but adds up each block's appointment lengths, so overlapping time is counted more than once.
WITH slots AS (
    SELECT appointment_id, provider_id, duration_min, scheduled_at AS starts_at,
           scheduled_at + duration_min * INTERVAL '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
),
flagged AS (
    SELECT appointment_id, provider_id, duration_min, starts_at,
           CASE WHEN starts_at <= MAX(ends_at) OVER (PARTITION BY provider_id, starts_at::date
                                                     ORDER BY starts_at, appointment_id
                                                     ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)
                THEN 0 ELSE 1 END AS new_block
    FROM slots
),
numbered AS (
    SELECT provider_id, duration_min, starts_at,
           SUM(new_block) OVER (PARTITION BY provider_id, starts_at::date ORDER BY starts_at, appointment_id) AS block_no
    FROM flagged
),
blocks AS (
    SELECT provider_id, starts_at::date AS day, SUM(duration_min) AS block_minutes
    FROM numbered
    GROUP BY provider_id, starts_at::date, block_no
)
SELECT provider_id, day, COUNT(*) AS busy_blocks, SUM(block_minutes) AS busy_minutes,
       MAX(block_minutes) AS longest_block_minutes
FROM blocks
GROUP BY provider_id, day
ORDER BY provider_id, day;
