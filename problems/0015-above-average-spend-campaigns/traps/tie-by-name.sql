-- Breaks spend ties by name instead of campaign_id.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(spend) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, name;
