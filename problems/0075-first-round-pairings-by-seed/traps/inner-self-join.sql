-- Joins each odd position to the next entrant with an inner join, so the entrant with a bye has no partner row and drops out.
WITH remaining AS (
    SELECT tournament_id, player_id,
           ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos
    FROM tournament_entries
    WHERE withdrawn_at IS NULL
)
SELECT a.tournament_id,
       (a.pos + 1) / 2 AS match_no,
       a.player_id     AS higher_seed_player,
       b.player_id     AS lower_seed_player
FROM remaining a
JOIN remaining b
  ON b.tournament_id = a.tournament_id
 AND b.pos = a.pos + 1
WHERE a.pos % 2 = 1
ORDER BY a.tournament_id, match_no;
