-- No bot filter at all: flagged clicks are counted as real ones.
SELECT c.campaign_id, c.name, COUNT(k.click_id) AS clicks
FROM campaigns AS c
LEFT JOIN clicks AS k ON k.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
