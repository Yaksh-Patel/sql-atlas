SELECT c.campaign_id,
       c.name,
       COUNT(k.click_id) AS clicks
FROM campaigns AS c
LEFT JOIN clicks AS k
       ON k.campaign_id = c.campaign_id
      AND NOT k.is_bot
GROUP BY c.campaign_id, c.name;
