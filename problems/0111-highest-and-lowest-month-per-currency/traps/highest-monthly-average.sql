-- Averages each month's opening rates first, then reports the month with the highest average (and its best day) and the month with the lowest: a one-day spike in an ordinary month is missed.
WITH monthly AS (
    SELECT currency,
           DATE_TRUNC('month', rate_date) AS month_start,
           AVG(open_rate) AS avg_open,
           MAX(open_rate) AS month_high,
           MIN(open_rate) AS month_low
    FROM fx_rates
    GROUP BY currency, DATE_TRUNC('month', rate_date)
),
high AS (
    SELECT DISTINCT ON (currency) currency, TO_CHAR(month_start, 'Mon-YYYY') AS high_month, month_high AS high_rate
    FROM monthly
    ORDER BY currency, avg_open DESC, month_start
),
low AS (
    SELECT DISTINCT ON (currency) currency, TO_CHAR(month_start, 'Mon-YYYY') AS low_month, month_low AS low_rate
    FROM monthly
    ORDER BY currency, avg_open, month_start
)
SELECT h.currency, h.high_month, h.high_rate, l.low_month, l.low_rate
FROM high h
JOIN low l ON l.currency = h.currency;
