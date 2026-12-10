WITH remaining AS (
    -- Number the entrants still in each cup by seed; the gaps left by withdrawals disappear.
    SELECT tournament_id, player_id,
           ROW_NUMBER() OVER (PARTITION BY tournament_id ORDER BY seed) AS pos,
           LEAD(player_id) OVER (PARTITION BY tournament_id ORDER BY seed) AS next_player
    FROM tournament_entries
    WHERE withdrawn_at IS NULL
)
-- Each odd position opens a match against the next entrant; the last odd one in an odd field has none (a bye).
SELECT tournament_id,
       (pos + 1) / 2 AS match_no,
       player_id     AS higher_seed_player,
       next_player   AS lower_seed_player
FROM remaining
WHERE pos % 2 = 1
ORDER BY tournament_id, match_no;
