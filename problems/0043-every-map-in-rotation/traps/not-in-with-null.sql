-- Double negation with NOT IN: a player with a no-map match has a NULL in the list, NOT IN is never true, and they qualify whatever they played.
SELECT p.player_id, p.handle,
       (SELECT COUNT(*)
        FROM match_players mp
        JOIN matches m ON m.match_id = mp.match_id
        JOIN maps    r ON r.map_id = m.map_id
        WHERE mp.player_id = p.player_id AND r.in_rotation) AS rotation_matches
FROM players p
WHERE NOT EXISTS (
    SELECT 1
    FROM maps r
    WHERE r.in_rotation
      AND r.map_id NOT IN (
          SELECT m.map_id
          FROM match_players mp
          JOIN matches m ON m.match_id = mp.match_id
          WHERE mp.player_id = p.player_id
      )
);
