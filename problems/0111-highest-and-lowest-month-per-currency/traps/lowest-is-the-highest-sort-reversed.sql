-- Sorts once (highest rate first, earliest day first) and takes the lowest as the last row of that sort: reversing the whole sort makes a tied lowest go to the latest day.
WITH ranked AS (
    SELECT currency, rate_date, open_rate,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date)     AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate ASC,  rate_date DESC) AS low_rank
    FROM fx_rates
)
SELECT currency,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE high_rank = 1) AS high_month,
       MAX(open_rate)                      FILTER (WHERE high_rank = 1) AS high_rate,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE low_rank = 1)  AS low_month,
       MAX(open_rate)                      FILTER (WHERE low_rank = 1)  AS low_rate
FROM ranked
WHERE high_rank = 1 OR low_rank = 1
GROUP BY currency;
