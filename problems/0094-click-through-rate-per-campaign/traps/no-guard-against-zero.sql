-- Divides by the impressions total without NULLIF, so a campaign whose days all show 0 impressions stops the query with a division-by-zero error.
SELECT c.campaign_id,
       c.name,
       COALESCE(SUM(s.impressions), 0) AS impressions,
       COALESCE(SUM(s.clicks), 0)      AS clicks,
       ROUND(100.0 * SUM(s.clicks) / SUM(s.impressions), 2) AS ctr_pct
FROM campaigns c
LEFT JOIN daily_ad_stats s ON s.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
