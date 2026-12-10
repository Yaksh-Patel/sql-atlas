-- No join or GROUP BY: one correlated subquery per figure, reading the campaign's days each time.
SELECT c.campaign_id,
       c.name,
       (SELECT COALESCE(SUM(impressions), 0) FROM daily_ad_stats s WHERE s.campaign_id = c.campaign_id) AS impressions,
       (SELECT COALESCE(SUM(clicks), 0) FROM daily_ad_stats s WHERE s.campaign_id = c.campaign_id) AS clicks,
       (SELECT ROUND(SUM(clicks) * 100.0 / NULLIF(SUM(impressions), 0), 2)
        FROM daily_ad_stats s WHERE s.campaign_id = c.campaign_id) AS ctr_pct
FROM campaigns c;
