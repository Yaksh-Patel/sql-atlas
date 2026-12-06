-- Relational division with a double NOT EXISTS: keep players for whom no rotation map is missing from their matches, and count their rotation matches in a subquery.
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
      AND NOT EXISTS (
          SELECT 1
          FROM match_players mp
          JOIN matches m ON m.match_id = mp.match_id
          WHERE mp.player_id = p.player_id
            AND m.map_id = r.map_id
      )
);
