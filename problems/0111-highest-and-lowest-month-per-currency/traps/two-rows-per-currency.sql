-- Keeps the highest day and the lowest day as two separate rows, each with the other side's columns blank, instead of folding them into one row per currency.
WITH ranked AS (
    SELECT currency, rate_date, open_rate,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date) AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY open_rate ASC,  rate_date) AS low_rank
    FROM fx_rates
)
SELECT currency,
       CASE WHEN high_rank = 1 THEN TO_CHAR(rate_date, 'Mon-YYYY') END AS high_month,
       CASE WHEN high_rank = 1 THEN open_rate END                      AS high_rate,
       CASE WHEN low_rank = 1 THEN TO_CHAR(rate_date, 'Mon-YYYY') END  AS low_month,
       CASE WHEN low_rank = 1 THEN open_rate END                       AS low_rate
FROM ranked
WHERE high_rank = 1 OR low_rank = 1;
