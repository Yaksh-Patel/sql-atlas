-- Joins pre-aggregated counts but forgets COALESCE: campaigns with no valid clicks show NULL instead of 0.
SELECT c.campaign_id, c.name, v.clicks
FROM campaigns AS c
LEFT JOIN (
    SELECT campaign_id, COUNT(*) AS clicks
    FROM clicks
    WHERE NOT is_bot
    GROUP BY campaign_id
) AS v ON v.campaign_id = c.campaign_id;
