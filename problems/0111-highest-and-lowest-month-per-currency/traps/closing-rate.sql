-- Ranks the days by close_rate instead of open_rate.
WITH ranked AS (
    SELECT currency, rate_date, close_rate,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY close_rate DESC, rate_date) AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY close_rate ASC,  rate_date) AS low_rank
    FROM fx_rates
)
SELECT currency,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE high_rank = 1) AS high_month,
       MAX(close_rate)                     FILTER (WHERE high_rank = 1) AS high_rate,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE low_rank = 1)  AS low_month,
       MAX(close_rate)                     FILTER (WHERE low_rank = 1)  AS low_rate
FROM ranked
WHERE high_rank = 1 OR low_rank = 1
GROUP BY currency;
