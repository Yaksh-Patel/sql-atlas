-- Starts from players and tests each platform with EXISTS and NOT EXISTS, which ignore the guests' NULL player_id.
SELECT p.player_id, p.handle
FROM players p
WHERE EXISTS (SELECT 1 FROM sessions s
              WHERE s.player_id = p.player_id AND s.platform = 'pc'
                AND s.started_at >= '2025-07-01' AND s.started_at < '2025-10-01')
  AND EXISTS (SELECT 1 FROM sessions s
              WHERE s.player_id = p.player_id AND s.platform = 'console'
                AND s.started_at >= '2025-07-01' AND s.started_at < '2025-10-01')
  AND NOT EXISTS (SELECT 1 FROM sessions s
                  WHERE s.player_id = p.player_id AND s.platform = 'mobile'
                    AND s.started_at >= '2025-07-01' AND s.started_at < '2025-10-01');
