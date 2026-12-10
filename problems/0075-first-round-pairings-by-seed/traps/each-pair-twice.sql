-- Self-joins the two entrants of each match on their match number with a.player_id <> b.player_id: every match comes out twice, once each way round, and the bye disappears.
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
 AND (b.pos + 1) / 2 = (a.pos + 1) / 2
 AND b.player_id <> a.player_id
ORDER BY a.tournament_id, match_no, a.pos;
