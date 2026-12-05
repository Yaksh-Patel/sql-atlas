-- The subquery averages every campaign ever run, not just the 2025 ones.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
  AND spend > (SELECT AVG(spend) FROM campaigns)
ORDER BY spend DESC, campaign_id;
