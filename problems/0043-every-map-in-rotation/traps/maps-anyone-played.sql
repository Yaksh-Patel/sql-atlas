-- Takes the target from the rotation maps that appear in matches, so a rotation map nobody has played is quietly dropped.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) = (
    SELECT COUNT(DISTINCT m2.map_id)
    FROM matches m2
    JOIN maps r2 ON r2.map_id = m2.map_id AND r2.in_rotation
);
