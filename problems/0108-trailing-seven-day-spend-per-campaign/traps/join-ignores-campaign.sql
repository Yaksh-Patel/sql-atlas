-- Self-join on the date range only: it forgets to match the campaign, so every other campaign's spend in those seven days is added in.
SELECT d.campaign_id,
       d.spend_date,
       d.amount,
       SUM(w.amount) AS spend_7d
FROM daily_spend AS d
JOIN daily_spend AS w
  ON w.spend_date BETWEEN d.spend_date - 6 AND d.spend_date
GROUP BY d.campaign_id, d.spend_date, d.amount
ORDER BY d.campaign_id, d.spend_date;
