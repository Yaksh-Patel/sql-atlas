-- Filters the average to 2025 but lists campaigns from every year that beat it.
SELECT campaign_id, name, spend
FROM campaigns
WHERE spend > (SELECT AVG(spend)
               FROM campaigns
               WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
