-- Counts a missing spend as 0 in the average, which drags it down and lets cheaper campaigns through.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
  AND spend > (SELECT AVG(COALESCE(spend, 0))
               FROM campaigns
               WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
