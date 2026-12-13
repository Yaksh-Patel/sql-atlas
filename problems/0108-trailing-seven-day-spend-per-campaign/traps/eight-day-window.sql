-- INTERVAL '7 days' PRECEDING plus the current day is eight calendar days: a spend exactly seven days earlier is wrongly kept.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date RANGE BETWEEN INTERVAL '7 days' PRECEDING AND CURRENT ROW) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
