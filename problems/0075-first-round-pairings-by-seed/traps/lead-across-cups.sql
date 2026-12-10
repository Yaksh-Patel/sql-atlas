-- Partitions ROW_NUMBER by cup but not LEAD, so the last entrant of an odd cup is paired with the top seed of the next cup instead of getting a bye.
WITH remaining AS (
    SELECT tournament_id, player_id,
           ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos,
           LEAD(player_id) OVER (ORDER BY tournament_id, seed) AS next_player
    FROM tournament_entries
    WHERE withdrawn_at IS NULL
)
SELECT tournament_id,
       (pos + 1) / 2 AS match_no,
       player_id     AS higher_seed_player,
       next_player   AS lower_seed_player
FROM remaining
WHERE pos % 2 = 1
ORDER BY tournament_id, match_no;
