-- Picks each currency's highest day and lowest day with two DISTINCT ON queries, each sorted with the earliest date as the tie-break, then joins them side by side.
WITH high AS (
    SELECT DISTINCT ON (currency) currency, rate_date, open_rate
    FROM fx_rates
    ORDER BY currency, open_rate DESC, rate_date
),
low AS (
    SELECT DISTINCT ON (currency) currency, rate_date, open_rate
    FROM fx_rates
    ORDER BY currency, open_rate, rate_date
)
SELECT h.currency,
       TO_CHAR(h.rate_date, 'Mon-YYYY') AS high_month,
       h.open_rate                      AS high_rate,
       TO_CHAR(l.rate_date, 'Mon-YYYY') AS low_month,
       l.open_rate                      AS low_rate
FROM high h
JOIN low l ON l.currency = h.currency;
