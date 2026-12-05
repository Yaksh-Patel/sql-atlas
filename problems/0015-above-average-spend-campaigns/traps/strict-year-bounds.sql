-- Strict comparisons on both ends of the year leave out campaigns that started on 1 January or 31 December.
SELECT campaign_id, name, spend
FROM campaigns
WHERE start_date > DATE '2025-01-01' AND start_date < DATE '2025-12-31'
  AND spend > (SELECT AVG(spend)
               FROM campaigns
               WHERE start_date > DATE '2025-01-01' AND start_date < DATE '2025-12-31')
ORDER BY spend DESC, campaign_id;
