-- name: One or two days of data
-- checks: ISK has a single day, which is both its highest and its lowest; CZK has two days in different months at the same rate, so both columns take the earlier one; EUR has a full history.
INSERT INTO fx_rates VALUES
    ('ISK', '2025-12-18', 172.4000, 172.9500),
    ('CZK', '2025-12-01',  28.6100,  28.6420),
    ('CZK', '2025-11-28',  28.6100,  28.5800),
    ('EUR', '2023-03-21',   1.1290,   1.1312),
    ('EUR', '2024-06-04',   1.1830,   1.1815),
    ('EUR', '2025-10-14',   1.1555,   1.1570);
