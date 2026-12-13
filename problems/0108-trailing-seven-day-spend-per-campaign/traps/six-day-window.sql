-- INTERVAL '5 days' PRECEDING plus the current day is only six calendar days: a spend exactly six days earlier is wrongly dropped.
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date RANGE BETWEEN INTERVAL '5 days' PRECEDING AND CURRENT ROW) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
