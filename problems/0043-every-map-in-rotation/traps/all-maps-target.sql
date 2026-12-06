-- Counts every map in the maps table as the target, retired ones included, so players who skipped a retired map never qualify.
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
GROUP BY p.player_id, p.handle
HAVING COUNT(DISTINCT m.map_id) = (SELECT COUNT(*) FROM maps);
