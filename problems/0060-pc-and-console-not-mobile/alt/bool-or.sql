-- One pass over the season's sessions: group by player and test each platform with bool_or in HAVING.
SELECT p.player_id, p.handle
FROM sessions s
JOIN players p ON p.player_id = s.player_id
WHERE s.started_at >= '2025-07-01' AND s.started_at < '2025-10-01'
GROUP BY p.player_id, p.handle
HAVING bool_or(s.platform = 'pc')
   AND bool_or(s.platform = 'console')
   AND NOT bool_or(s.platform = 'mobile');
