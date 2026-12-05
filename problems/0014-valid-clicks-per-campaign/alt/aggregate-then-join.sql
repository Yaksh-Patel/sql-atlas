-- Count valid clicks per campaign first, then LEFT JOIN the counts and turn a missing count into 0 with COALESCE.
SELECT c.campaign_id,
       c.name,
       COALESCE(v.clicks, 0) AS clicks
FROM campaigns AS c
LEFT JOIN (
    SELECT campaign_id, COUNT(*) AS clicks
    FROM clicks
    WHERE NOT is_bot
    GROUP BY campaign_id
) AS v ON v.campaign_id = c.campaign_id;
