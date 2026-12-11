-- Takes a window average over every campaign from 2025 on and filters to 2025 only afterwards, so 2026 campaigns raise the average.
SELECT campaign_id, name, spend FROM (
  SELECT campaign_id, name, spend, start_date, AVG(spend) OVER () AS a FROM campaigns WHERE start_date >= DATE '2025-01-01'
) t WHERE start_date < DATE '2026-01-01' AND spend > a
ORDER BY spend DESC, campaign_id;
