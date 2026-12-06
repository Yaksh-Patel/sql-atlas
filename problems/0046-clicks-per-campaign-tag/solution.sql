SELECT COALESCE(LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)')), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY 1;
