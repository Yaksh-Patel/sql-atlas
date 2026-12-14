CREATE TABLE fx_rates (
    currency   text          NOT NULL,
    rate_date  date          NOT NULL,
    open_rate  numeric(12,4) NOT NULL,
    close_rate numeric(12,4) NOT NULL,
    PRIMARY KEY (currency, rate_date)
);
