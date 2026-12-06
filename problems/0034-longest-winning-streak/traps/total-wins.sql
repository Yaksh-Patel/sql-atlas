-- Counts all of a player's wins in the season instead of the longest run of consecutive wins.
SELECT mp.player_id,
       COUNT(*) AS streak_length,
       MIN(m.started_at) AS first_match_at,
       MAX(m.started_at) AS last_match_at
FROM match_players mp
JOIN matches m ON m.match_id = mp.match_id
JOIN seasons s ON s.season_id = 2502
WHERE m.started_at >= s.starts_at AND m.started_at < s.ends_at
  AND mp.result = 'win'
GROUP BY mp.player_id
ORDER BY streak_length DESC, mp.player_id;
