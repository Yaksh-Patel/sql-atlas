-- name: Highest and lowest in one month
-- checks: NOK swung to both its highest and its lowest opening rate in August 2024, so that one month fills both columns; EUR is an ordinary currency beside it.
INSERT INTO fx_rates VALUES
    ('NOK', '2023-10-25', 11.8400, 11.8520),
    ('NOK', '2024-03-14', 11.9800, 11.9710),
    ('NOK', '2024-08-01', 11.9500, 12.0900),
    ('NOK', '2024-08-05', 12.4120, 12.1050),
    ('NOK', '2024-08-08', 11.6030, 11.7400),
    ('NOK', '2024-08-22', 12.0010, 11.9930),
    ('NOK', '2025-01-09', 12.1500, 12.1620),
    ('EUR', '2023-07-18',  1.1395,  1.1410),
    ('EUR', '2024-04-09',  1.1620,  1.1604),
    ('EUR', '2025-02-26',  1.1880,  1.1872),
    ('EUR', '2025-09-30',  1.1712,  1.1735);
