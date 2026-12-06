-- LIKE '%utm_campaign=%' and a split on 'utm_campaign=' also match inside orig_utm_campaign=, so a shared link takes the original campaign's tag.
SELECT CASE WHEN landing_url LIKE '%utm_campaign=%'
            THEN LOWER(split_part(split_part(split_part(landing_url, '#', 1), 'utm_campaign=', 2), '&', 1))
            ELSE '(untagged)'
       END AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks
GROUP BY 1;
