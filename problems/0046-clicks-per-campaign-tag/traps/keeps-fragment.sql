-- The value stops only at the next '&', so a fragment straight after it ('#reviews') becomes part of the tag.
SELECT COALESCE(LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&]+)')), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY 1;
