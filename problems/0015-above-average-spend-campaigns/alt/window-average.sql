-- Put the 2025 average next to every 2025 campaign with AVG() OVER (), then filter in an outer query.
SELECT campaign_id, name, spend
FROM (
    SELECT campaign_id, name, spend, AVG(spend) OVER () AS avg_spend
    FROM campaigns
    WHERE EXTRACT(YEAR FROM start_date) = 2025
) AS c
WHERE spend > avg_spend
ORDER BY spend DESC, campaign_id;
