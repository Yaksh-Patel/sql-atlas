-- Reads "current rotation" as matches from 2025 only.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
WHERE m.started_at >= '2025-01-01'
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation);
