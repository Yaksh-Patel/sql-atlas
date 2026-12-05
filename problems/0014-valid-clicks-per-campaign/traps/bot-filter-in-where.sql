-- The bot filter is in WHERE: it rejects the NULL-filled rows, turning the LEFT JOIN back into an inner join.
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns AS c
LEFT JOIN clicks AS k ON k.campaign_id = c.campaign_id
WHERE k.is_bot = false
GROUP BY c.campaign_id, c.name;
