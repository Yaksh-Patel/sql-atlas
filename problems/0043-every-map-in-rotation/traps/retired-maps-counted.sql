-- Counts the different maps over all of a player's matches, retired maps included, and compares with the size of the rotation.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN players p ON p.player_id = mp.player_id
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps WHERE in_rotation);
