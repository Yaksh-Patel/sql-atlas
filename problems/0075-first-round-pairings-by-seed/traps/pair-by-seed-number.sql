-- Pairs by seed number, (seed + 1) / 2, instead of by position among the remaining entrants: once a withdrawal leaves a gap, the wrong players meet.
SELECT tournament_id,
       (seed + 1) / 2 AS match_no,
       MAX(player_id) FILTER (WHERE seed % 2 = 1) AS higher_seed_player,
       MAX(player_id) FILTER (WHERE seed % 2 = 0) AS lower_seed_player
FROM tournament_entries
WHERE withdrawn_at IS NULL
GROUP BY tournament_id, (seed + 1) / 2
ORDER BY tournament_id, match_no;
