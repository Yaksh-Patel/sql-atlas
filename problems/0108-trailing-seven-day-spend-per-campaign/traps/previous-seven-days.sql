-- Takes the seven days before the row's date and leaves out the day itself, so a day's own spend is missing (and the first day has no total at all).
SELECT campaign_id,
       spend_date,
       amount,
       SUM(amount) OVER (PARTITION BY campaign_id ORDER BY spend_date RANGE BETWEEN INTERVAL '7 days' PRECEDING AND INTERVAL '1 day' PRECEDING) AS spend_7d
FROM daily_spend
ORDER BY campaign_id, spend_date;
