-- Rounds the average to a whole number before comparing.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT ROUND(AVG(spend)) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
