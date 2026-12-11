-- The average covers 2025 onwards with no upper bound, so 2026 campaigns raise it.
SELECT campaign_id, name, spend FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01' AND spend > (SELECT AVG(spend) FROM campaigns WHERE start_date >= DATE '2025-01-01')
ORDER BY spend DESC, campaign_id;
