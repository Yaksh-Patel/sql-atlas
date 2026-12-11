-- Counts distinct click times: two valid clicks in the same second count once.
SELECT c.campaign_id, c.name, COUNT(DISTINCT k.clicked_at) AS clicks
FROM campaigns c
LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
GROUP BY c.campaign_id, c.name;
