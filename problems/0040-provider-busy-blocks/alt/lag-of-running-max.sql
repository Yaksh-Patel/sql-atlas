-- Take the running latest end including each slot, then LAG it one row to get the latest end before the slot.
WITH slots AS (
    SELECT appointment_id, provider_id, scheduled_at AS starts_at,
           scheduled_at + duration_min * INTERVAL '1 minute' AS ends_at
    FROM appointments
    WHERE status <> 'cancelled'
),
running AS (
    SELECT *,
           MAX(ends_at) OVER (PARTITION BY provider_id, starts_at::date
                              ORDER BY starts_at, appointment_id
                              ROWS UNBOUNDED PRECEDING) AS max_end_so_far
    FROM slots
),
flagged AS (
    SELECT *,
           CASE WHEN LAG(max_end_so_far) OVER w >= starts_at THEN 0 ELSE 1 END AS new_block
    FROM running
    WINDOW w AS (PARTITION BY provider_id, starts_at::date ORDER BY starts_at, appointment_id)
),
blocks AS (
    SELECT provider_id, starts_at::date AS day, MIN(starts_at) AS block_start, MAX(ends_at) AS block_end
    FROM (SELECT *, SUM(new_block) OVER (PARTITION BY provider_id, starts_at::date
                                         ORDER BY starts_at, appointment_id) AS block_no
          FROM flagged) n
    GROUP BY provider_id, starts_at::date, block_no
)
SELECT provider_id, day,
       COUNT(*) AS busy_blocks,
       SUM(EXTRACT(EPOCH FROM block_end - block_start))::int / 60 AS busy_minutes,
       MAX(EXTRACT(EPOCH FROM block_end - block_start))::int / 60 AS longest_block_minutes
FROM blocks
GROUP BY provider_id, day
ORDER BY provider_id, day;
