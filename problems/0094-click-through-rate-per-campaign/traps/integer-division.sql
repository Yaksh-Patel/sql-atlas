-- Divides one whole-number sum by another, which Postgres does in whole numbers: every rate under 100% comes out 0.
SELECT c.campaign_id,
       c.name,
       COALESCE(SUM(s.impressions), 0) AS impressions,
       COALESCE(SUM(s.clicks), 0)      AS clicks,
       ROUND(SUM(s.clicks) / NULLIF(SUM(s.impressions), 0) * 100, 2) AS ctr_pct
FROM campaigns c
LEFT JOIN daily_ad_stats s ON s.campaign_id = c.campaign_id
GROUP BY c.campaign_id, c.name;
