-- Formats the month with 'Month-YYYY', which pads every month name to nine characters ('May      -2024') instead of the three-letter form.
WITH ranked AS (
    SELECT currency, rate_date, open_rate,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date) AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate ASC,  rate_date) AS low_rank
    FROM fx_rates
)
SELECT currency,
       MAX(TO_CHAR(rate_date, 'Month-YYYY')) FILTER (WHERE high_rank = 1) AS high_month,
       MAX(open_rate)                        FILTER (WHERE high_rank = 1) AS high_rate,
       MAX(TO_CHAR(rate_date, 'Month-YYYY')) FILTER (WHERE low_rank = 1)  AS low_month,
       MAX(open_rate)                        FILTER (WHERE low_rank = 1)  AS low_rate
FROM ranked
WHERE high_rank = 1 OR low_rank = 1
GROUP BY currency;
