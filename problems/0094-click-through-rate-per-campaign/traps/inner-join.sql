-- Joins with an inner JOIN, so a campaign with no rows in daily_ad_stats disappears instead of showing 0, 0 and NULL.
SELECT c.campaign_id,
       c.name,
       SUM(s.impressions) AS impressions,
       SUM(s.clicks)      AS clicks,
       ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2) AS ctr_pct
FROM campaigns c
JOIN daily_ad_stats s ON s.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
