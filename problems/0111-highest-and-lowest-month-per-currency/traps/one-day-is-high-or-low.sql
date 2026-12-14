-- Tags each picked day as either the high or the low with one CASE, so a day that is both (a currency with a single day) only fills the high columns.
WITH ranked AS (
    SELECT currency, rate_date, open_rate,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date) AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate ASC,  rate_date) AS low_rank
    FROM fx_rates
),
picked AS (
    SELECT currency, rate_date, open_rate,
           CASE WHEN high_rank = 1 THEN 'high' ELSE 'low' END AS side
    FROM ranked
    WHERE high_rank = 1 OR low_rank = 1
)
SELECT currency,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE side = 'high') AS high_month,
       MAX(open_rate)                      FILTER (WHERE side = 'high') AS high_rate,
       MAX(TO_CHAR(rate_date, 'Mon-YYYY')) FILTER (WHERE side = 'low')  AS low_month,
       MAX(open_rate)                      FILTER (WHERE side = 'low')  AS low_rate
FROM picked
GROUP BY currency;
