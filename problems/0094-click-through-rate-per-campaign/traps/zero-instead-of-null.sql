-- Wraps the rate in COALESCE(…, 0), so a campaign with no impressions shows a 0.00% rate instead of NULL (no rate at all).
SELECT c.campaign_id,
       c.name,
       COALESCE(SUM(s.impressions), 0) AS impressions,
       COALESCE(SUM(s.clicks), 0)      AS clicks,
       COALESCE(ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2), 0) AS ctr_pct
FROM campaigns c
LEFT JOIN daily_ad_stats s ON s.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
