-- Sweep line: each slot adds 1 at its start and removes 1 at its end; a block starts whenever the count rises from 0 (starts sort before ends at the same instant, so touching slots stay merged).
WITH slots AS (
    SELECT appointment_id, provider_id, scheduled_at AS starts_at,
           scheduled_at + duration_min * INTERVAL '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
),
events AS (
    SELECT provider_id, appointment_id, starts_at AS t, 1 AS delta FROM slots
    UNION ALL
    SELECT provider_id, appointment_id, ends_at, -1 FROM slots
),
running AS (
    SELECT *,
           SUM(delta) OVER (PARTITION BY provider_id, t::date
                            ORDER BY t, delta DESC, appointment_id
                            ROWS UNBOUNDED PRECEDING) AS in_progress
    FROM events
),
numbered AS (
    SELECT *,
           SUM(CASE WHEN delta = 1 AND in_progress = 1 THEN 1 ELSE 0 END)
               OVER (PARTITION BY provider_id, t::date
                     ORDER BY t, delta DESC, appointment_id
                     ROWS UNBOUNDED PRECEDING) AS block_no
    FROM running
),
blocks AS (
    SELECT provider_id, t::date AS day,
           (EXTRACT(EPOCH FROM MAX(t) - MIN(t)) / 60)::int AS block_minutes
    FROM numbered
    GROUP BY provider_id, t::date, block_no
)
SELECT provider_id, day, COUNT(*) AS busy_blocks, SUM(block_minutes) AS busy_minutes,
       MAX(block_minutes) AS longest_block_minutes
FROM blocks
GROUP BY provider_id, day
ORDER BY provider_id, day;
