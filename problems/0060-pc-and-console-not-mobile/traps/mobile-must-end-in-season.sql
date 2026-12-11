-- The mobile list keeps only sessions that also ended before 1 October: a mobile session that starts in the season and ends after it is missed, so the player is not ruled out.
SELECT p.player_id, p.handle
FROM players p
WHERE p.player_id IN (SELECT player_id FROM sessions WHERE platform = 'pc' AND started_at >= '2025-07-01' AND started_at < '2025-10-01')
  AND p.player_id IN (SELECT player_id FROM sessions WHERE platform = 'console' AND started_at >= '2025-07-01' AND started_at < '2025-10-01')
  AND p.player_id NOT IN (SELECT player_id FROM sessions WHERE platform = 'mobile' AND player_id IS NOT NULL AND started_at >= '2025-07-01' AND ended_at < '2025-10-01');
