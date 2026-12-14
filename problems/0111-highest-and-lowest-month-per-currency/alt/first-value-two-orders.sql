-- Uses FIRST_VALUE over two differently sorted windows, so every row carries its currency's highest and lowest day; DISTINCT then keeps one row per currency.
SELECT DISTINCT
       currency,
       TO_CHAR(FIRST_VALUE(rate_date) OVER (PARTITION BY currency ORDER BY open_rate DESC, rate_date), 'Mon-YYYY') AS high_month,
       MAX(open_rate) OVER (PARTITION BY currency)                                                               AS high_rate,
       TO_CHAR(FIRST_VALUE(rate_date) OVER (PARTITION BY currency ORDER BY open_rate, rate_date), 'Mon-YYYY')      AS low_month,
       MIN(open_rate) OVER (PARTITION BY currency)                                                               AS low_rate
FROM fx_rates;
