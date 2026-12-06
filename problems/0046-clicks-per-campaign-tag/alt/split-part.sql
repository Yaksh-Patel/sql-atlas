-- No regular expressions: cut off the fragment, keep the query string with a leading '&', then split on '&utm_campaign=' and on the next '&'.
WITH tagged AS (
    SELECT split_part(
               split_part('&' || split_part(split_part(landing_url, '#', 1), '?', 2), '&utm_campaign=', 2),
               '&', 1) AS tag
    FROM clicks
)
SELECT COALESCE(NULLIF(LOWER(tag), ''), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM tagged
GROUP BY 1;
