-- COUNT(*) counts matches, not maps: a player who played one map several times reaches the target without covering the rotation.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
GROUP BY p.player_id, p.handle
HAVING COUNT(*) >= (SELECT COUNT(*) FROM maps WHERE in_rotation);
