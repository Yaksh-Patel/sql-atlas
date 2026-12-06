-- No COALESCE: clicks without a utm_campaign land in a NULL group instead of '(untagged)'.
SELECT LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)')) AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY 1;
