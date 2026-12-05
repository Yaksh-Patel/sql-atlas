-- Patches the WHERE with IS NULL: keeps campaigns with no clicks at all, but still drops those whose clicks were all bots.
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns AS c
LEFT JOIN clicks AS k ON k.campaign_id = c.campaign_id
WHERE k.is_bot = false OR k.is_bot IS NULL
GROUP BY c.campaign_id, c.name;
