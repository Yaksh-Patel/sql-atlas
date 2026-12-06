-- Filters rotation maps only inside the HAVING, so rotation_matches also counts matches on retired maps and matches with no map.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN players p ON p.player_id = mp.player_id
LEFT JOIN maps r ON r.map_id = m.map_id
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) FILTER (WHERE r.in_rotation)
     = (SELECT COUNT(*) FROM maps WHERE in_rotation);
