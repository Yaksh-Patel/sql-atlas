-- AVG(DISTINCT spend): campaigns with the same spend count once in the average.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(DISTINCT spend) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
