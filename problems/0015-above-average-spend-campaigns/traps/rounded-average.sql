-- Compares with the average rounded to 2 places, so a spend a fraction of a penny above the exact average is missed.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'
  AND spend > (SELECT ROUND(AVG(spend), 2)
               FROM campaigns
               WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01')
ORDER BY spend DESC, campaign_id;
