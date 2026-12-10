-- Number the remaining entrants, put each pair of positions into one group with (pos + 1) / 2, and pick the odd and even member with FILTER.
WITH remaining AS (
    SELECT tournament_id, player_id,
           ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos
    FROM tournament_entries
    WHERE withdrawn_at IS NULL
)
SELECT tournament_id,
       (pos + 1) / 2 AS match_no,
       MAX(player_id) FILTER (WHERE pos % 2 = 1) AS higher_seed_player,
       MAX(player_id) FILTER (WHERE pos % 2 = 0) AS lower_seed_player
FROM remaining
GROUP BY tournament_id, (pos + 1) / 2
ORDER BY tournament_id, match_no;
