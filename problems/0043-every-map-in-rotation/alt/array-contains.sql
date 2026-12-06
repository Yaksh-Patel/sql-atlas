-- Collects each player's rotation maps into an array and keeps the player when it contains every rotation map (@>).
SELECT p.player_id, p.handle, COUNT(*) AS rotation_matches
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN maps    r ON r.map_id = m.map_id AND r.in_rotation
JOIN players p ON p.player_id = mp.player_id
GROUP BY p.player_id, p.handle
HAVING array_agg(m.map_id) @> (SELECT array_agg(map_id) FROM maps WHERE in_rotation);
