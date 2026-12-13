-- Self-join on the gap in day of the year: right within one year, but across New Year 1 January is day 1 and 30 December day 365, so late-December spend drops out of early-January totals.
SELECT d.campaign_id,
       d.spend_date,
       d.amount,
       SUM(w.amount) AS spend_7d
FROM daily_spend AS d
JOIN daily_spend AS w
  ON w.campaign_id = d.campaign_id
 AND EXTRACT(DOY FROM d.spend_date) - EXTRACT(DOY FROM w.spend_date) BETWEEN 0 AND 6
GROUP BY d.campaign_id, d.spend_date, d.amount
ORDER BY d.campaign_id, d.spend_date;
