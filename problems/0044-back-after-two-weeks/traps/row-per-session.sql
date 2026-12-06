-- Looks up the latest earlier play day for every session, not every day: a return day with several sessions is reported once per session.
SELECT s.player_id,
       prev.day                        AS last_played_on,
       s.started_at::date              AS returned_on,
       s.started_at::date - prev.day   AS days_away
FROM sessions s
CROSS JOIN LATERAL (
    SELECT MAX(p.started_at::date) AS day
    FROM sessions p
    WHERE p.player_id = s.player_id
      AND p.started_at::date < s.started_at::date
) prev
WHERE s.started_at::date - prev.day >= 14
  AND s.started_at >= '2024-01-01' AND s.started_at < '2025-01-01'
ORDER BY returned_on, player_id;
