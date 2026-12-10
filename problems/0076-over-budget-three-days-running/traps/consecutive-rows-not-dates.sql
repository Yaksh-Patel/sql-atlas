-- Finds runs of consecutive rows among the days with charges (two ROW_NUMBERs), so a date with no charges at all doesn't break a run.
WITH daily AS (
    SELECT ch.campaign_id, ch.charged_at::date AS spend_day,
           SUM(ch.amount) - MAX(c.daily_cap) AS over_by,
           SUM(ch.amount) > MAX(c.daily_cap) AS is_over
    FROM ad_charges ch
    JOIN campaigns c ON c.campaign_id = ch.campaign_id
    GROUP BY ch.campaign_id, ch.charged_at::date
),
grouped AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day)
         - ROW_NUMBER() OVER (PARTITION BY campaign_id, is_over ORDER BY spend_day) AS grp
    FROM daily
)
SELECT campaign_id, MIN(spend_day) AS first_day, MAX(spend_day) AS last_day,
       COUNT(*) AS days, SUM(over_by) AS overspend
FROM grouped
WHERE is_over
GROUP BY campaign_id, grp
HAVING COUNT(*) >= 3
ORDER BY campaign_id, first_day;
