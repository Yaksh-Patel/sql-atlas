-- COUNT(*) counts the NULL-filled row the LEFT JOIN adds, so a campaign with no valid clicks shows 1.
SELECT c.campaign_id, c.name, COUNT(*) AS clicks
FROM campaigns AS c
LEFT JOIN clicks AS k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
GROUP BY c.campaign_id, c.name;
