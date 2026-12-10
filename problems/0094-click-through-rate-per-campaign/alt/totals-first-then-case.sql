-- Add up each campaign's days in a subquery first, then LEFT JOIN the totals to campaigns and guard the division with CASE instead of NULLIF.
SELECT c.campaign_id,
       c.name,
       COALESCE(t.impressions, 0) AS impressions,
       COALESCE(t.clicks, 0)      AS clicks,
       CASE WHEN t.impressions > 0
            THEN ROUND(t.clicks::numeric / t.impressions * 100, 2)
       END AS ctr_pct
FROM campaigns c
LEFT JOIN (
    SELECT campaign_id, SUM(impressions) AS impressions, SUM(clicks) AS clicks
    FROM daily_ad_stats
    GROUP BY campaign_id
) t ON t.campaign_id = c.campaign_id;
