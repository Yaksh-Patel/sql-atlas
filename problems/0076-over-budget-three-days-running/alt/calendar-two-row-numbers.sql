-- Build every calendar date of each campaign's charge history with generate_series, mark each date over or not (no charges = not over), and find runs with the difference of two ROW_NUMBERs.
WITH daily AS (
    SELECT campaign_id, charged_at::date AS spend_day, SUM(amount) AS day_spend
    FROM ad_charges
    GROUP BY campaign_id, charged_at::date
),
calendar AS (
    SELECT campaign_id, gs::date AS spend_day
    FROM (SELECT campaign_id, MIN(spend_day) AS first_d, MAX(spend_day) AS last_d
          FROM daily GROUP BY campaign_id) span
    CROSS JOIN LATERAL generate_series(first_d, last_d, interval '1 day') AS gs
),
marked AS (
    SELECT k.campaign_id, k.spend_day,
           COALESCE(d.day_spend > c.daily_cap, false) AS is_over,
           d.day_spend - c.daily_cap AS over_by
    FROM calendar k
    JOIN campaigns c ON c.campaign_id = k.campaign_id
    LEFT JOIN daily d ON d.campaign_id = k.campaign_id AND d.spend_day = k.spend_day
),
grouped AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day)
         - ROW_NUMBER() OVER (PARTITION BY campaign_id, is_over ORDER BY spend_day) AS grp
    FROM marked
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM grouped
WHERE is_over
GROUP BY campaign_id, grp
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
