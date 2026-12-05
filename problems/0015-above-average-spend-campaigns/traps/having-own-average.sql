-- Compares in HAVING after grouping by campaign: each group's average is the campaign's own spend, so nothing is ever above it.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
GROUP BY campaign_id
HAVING spend > AVG(spend)
ORDER BY spend DESC, campaign_id;
