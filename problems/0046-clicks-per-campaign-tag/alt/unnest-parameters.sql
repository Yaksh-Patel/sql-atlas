-- Splits each query string into its name=value pairs and keeps the pair named utm_campaign; LEFT JOIN LATERAL keeps clicks without one.
SELECT COALESCE(LOWER(p.value), '(untagged)') AS campaign_tag,
       COUNT(*) AS clicks
FROM clicks c
LEFT JOIN LATERAL (
    SELECT split_part(pair, '=', 2) AS value
    FROM unnest(string_to_array(split_part(split_part(c.landing_url, '#', 1), '?', 2), '&')) AS pair
    WHERE split_part(pair, '=', 1) = 'utm_campaign'
) p ON true
GROUP BY 1;
