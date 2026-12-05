-- Name the 2025 campaigns once in a CTE, compute the average from it, and cross join the single average row.
WITH y2025 AS (
    SELECT campaign_id, name, spend
    FROM campaigns
    WHERE start_date BETWEEN DATE '2025-01-01' AND DATE '2025-12-31'
),
avg_spend AS (
    SELECT AVG(spend) AS a FROM y2025
)
SELECT y.campaign_id, y.name, y.spend
FROM y2025 AS y
CROSS JOIN avg_spend
WHERE y.spend > avg_spend.a
ORDER BY y.spend DESC, y.campaign_id;
