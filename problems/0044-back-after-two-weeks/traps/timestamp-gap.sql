-- Measures the gap between timestamps: late at night then early in the morning 14 dates later is under 14 × 24 hours, and the days in the interval undercount.
WITH gaps AS (
    SELECT player_id, started_at,
           LAG(started_at) OVER (PARTITION BY player_id ORDER BY started_at) AS prev_started_at
    FROM sessions
)
SELECT player_id,
       prev_started_at::date AS last_played_on,
       started_at::date      AS returned_on,
       EXTRACT(DAY FROM started_at - prev_started_at)::int AS days_away
FROM gaps
WHERE started_at - prev_started_at >= INTERVAL '14 days'
  AND started_at >= '2024-01-01' AND started_at < '2025-01-01'
ORDER BY returned_on, player_id;
