-- Uses >= instead of >, so a campaign exactly at the average is returned as "above" it.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
  AND spend >= (SELECT AVG(spend)
                FROM campaigns
                WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
