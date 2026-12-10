-- Number the remaining entrants, then LEFT JOIN each odd position to the entrant one place below it in the same cup; the LEFT JOIN keeps the bye.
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
LEFT JOIN remaining b
       ON b.tournament_id = a.tournament_id
      AND (b.pos + 1) / 2 = (a.pos + 1) / 2
      AND b.pos > a.pos
WHERE a.pos % 2 = 1
ORDER BY a.tournament_id, match_no;
