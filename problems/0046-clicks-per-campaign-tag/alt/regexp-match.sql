-- regexp_match returns the capture groups as an array (NULL when there is no match); [1] is the value.
SELECT COALESCE(LOWER((regexp_match(landing_url, '[?&]utm_campaign=([^&#]+)'))[1]), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY COALESCE(LOWER((regexp_match(landing_url, '[?&]utm_campaign=([^&#]+)'))[1]), '(untagged)');
