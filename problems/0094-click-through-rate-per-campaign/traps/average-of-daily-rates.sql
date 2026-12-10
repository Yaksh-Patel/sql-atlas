-- Averages each day's click-through rate, so a quiet day with 500 impressions weighs as much as a busy day with 12,000.
SELECT c.campaign_id,
       c.name,
       COALESCE(SUM(s.impressions), 0) AS impressions,
       COALESCE(SUM(s.clicks), 0)      AS clicks,
       ROUND(AVG(100.0 * s.clicks / NULLIF(s.impressions, 0)), 2) AS ctr_pct
FROM campaigns c
LEFT JOIN daily_ad_stats s ON s.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
