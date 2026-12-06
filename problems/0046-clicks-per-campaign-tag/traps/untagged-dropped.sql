-- regexp_matches is a set-returning function: a URL with no match gives no row at all, so the untagged clicks silently disappear.
SELECT campaign_tag, COUNT(*) AS clicks
FROM (
    SELECT LOWER((regexp_matches(landing_url, '[?&]utm_campaign=([^&#]+)'))[1]) AS campaign_tag
    FROM clicks
) tags
GROUP BY campaign_tag;
