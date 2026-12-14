-- Groups by the month number alone, so May 2023 and May 2024 fall in one group, then labels each group with the year of its first day.
WITH monthly AS (
    SELECT currency,
           EXTRACT(MONTH FROM rate_date) AS month_no,
           MIN(rate_date)  AS first_day,
           MAX(open_rate)  AS month_high,
           MIN(open_rate)  AS month_low
    FROM fx_rates
    GROUP BY currency, EXTRACT(MONTH FROM rate_date)
),
high AS (
    SELECT DISTINCT ON (currency) currency, TO_CHAR(first_day, 'Mon-YYYY') AS high_month, month_high AS high_rate
    FROM monthly
    ORDER BY currency, month_high DESC, first_day
),
low AS (
    SELECT DISTINCT ON (currency) currency, TO_CHAR(first_day, 'Mon-YYYY') AS low_month, month_low AS low_rate
    FROM monthly
    ORDER BY currency, month_low, first_day
)
SELECT h.currency, h.high_month, h.high_rate, l.low_month, l.low_rate
FROM high h
JOIN low l ON l.currency = h.currency;
