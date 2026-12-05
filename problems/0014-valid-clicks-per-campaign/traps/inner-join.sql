-- An inner join keeps only campaigns with at least one valid click; the zero rows disappear.
SELECT c.campaign_id, c.name, COUNT(*) AS clicks
FROM campaigns AS c
JOIN clicks AS k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
GROUP BY c.campaign_id, c.name;
