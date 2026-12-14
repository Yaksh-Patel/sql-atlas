-- Takes MAX and MIN of the month label alongside MAX and MIN of the rate, as if they came from the same row: the label is just the alphabetically last and first month.
SELECT currency,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) AS high_month,
       MAX(open_rate)                      AS high_rate,
       MIN(TO_CHAR(rate_date, 'Mon-YYYY')) AS low_month,
       MIN(open_rate)                      AS low_rate
FROM fx_rates
GROUP BY currency;
