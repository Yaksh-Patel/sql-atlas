-- Forgets to drop withdrawn entrants, so players who pulled out are still drawn into matches.
WITH entrants AS (
    SELECT tournament_id, player_id,
           ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos,
           LEAD(player_id) OVER (PARTITION BY tournament_id ORDER BY seed) AS next_player
    FROM tournament_entries
)
SELECT tournament_id,
       (pos + 1) / 2 AS match_no,
       player_id     AS higher_seed_player,
       next_player   AS lower_seed_player
FROM entrants
WHERE pos % 2 = 1
ORDER BY tournament_id, match_no;
