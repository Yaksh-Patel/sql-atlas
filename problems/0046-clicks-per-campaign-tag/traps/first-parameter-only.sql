-- Reads only the first parameter of the query string, so a utm_campaign that comes after utm_source is missed.
WITH first_param AS (
    SELECT split_part(split_part(split_part(landing_url, '#', 1), '?', 2), '&', 1) AS param
    FROM clicks
)
SELECT CASE WHEN param LIKE 'utm\_campaign=%' THEN LOWER(substr(param, 14)) ELSE '(untagged)' END AS campaign_tag,
       COUNT(*) AS clicks
FROM first_param
GROUP BY 1;
