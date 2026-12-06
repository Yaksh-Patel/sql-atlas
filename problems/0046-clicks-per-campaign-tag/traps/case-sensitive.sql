-- Never lower-cases the value, so Spring-Bulbs and spring-bulbs are counted as two campaigns.
SELECT COALESCE(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)'), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY 1;
