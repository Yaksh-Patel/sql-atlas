-- Finds the highest and lowest rate with MAX and MIN, then joins back to the days with those rates: a rate reached on two days gives two rows.
WITH extremes AS (
    SELECT currency, MAX(open_rate) AS high_rate, MIN(open_rate) AS low_rate
    FROM fx_rates
    GROUP BY currency
)
SELECT e.currency,
       TO_CHAR(h.rate_date, 'Mon-YYYY') AS high_month,
       e.high_rate,
       TO_CHAR(l.rate_date, 'Mon-YYYY') AS low_month,
       e.low_rate
FROM extremes e
JOIN fx_rates h ON h.currency = e.currency AND h.open_rate = e.high_rate
JOIN fx_rates l ON l.currency = e.currency AND l.open_rate = e.low_rate;
