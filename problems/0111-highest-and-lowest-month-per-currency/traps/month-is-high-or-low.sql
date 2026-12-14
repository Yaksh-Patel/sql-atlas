-- Works month by month and tags each month as either the high month or the low month with one CASE, so when the highest and lowest days fall in the same month, the low columns come out blank.
WITH monthly AS (
    SELECT currency,
           DATE_TRUNC('month', rate_date) AS month_start,
           MAX(open_rate) AS month_high,
           MIN(open_rate) AS month_low
    FROM fx_rates
    GROUP BY currency, DATE_TRUNC('month', rate_date)
),
ranked AS (
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY month_high DESC, month_start) AS high_rank,
           ROW_NUMBER() OVER (PARTITION BY currency ORDER BY month_low,       month_start) AS low_rank
    FROM monthly
),
tagged AS (
    SELECT *,
           CASE WHEN high_rank = 1 THEN 'high' WHEN low_rank = 1 THEN 'low' END AS side
    FROM ranked
)
SELECT currency,
       MAX(TO_CHAR(month_start, 'Mon-YYYY')) FILTER (WHERE side = 'high') AS high_month,
       MAX(month_high)                       FILTER (WHERE side = 'high') AS high_rate,
       MAX(TO_CHAR(month_start, 'Mon-YYYY')) FILTER (WHERE side = 'low')  AS low_month,
       MAX(month_low)                        FILTER (WHERE side = 'low')  AS low_rate
FROM tagged
WHERE side IS NOT NULL
GROUP BY currency;
