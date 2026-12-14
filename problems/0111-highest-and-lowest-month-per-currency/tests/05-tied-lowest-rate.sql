-- name: Tied lowest rate
-- checks: DKK opens at its lowest rate in September 2024 and again in April 2025; PLN ties on both its highest (July 2023, February 2025) and its lowest (January 2024, October 2024). The lowest also takes the earliest day, not the latest. Later days go in first.
INSERT INTO fx_rates VALUES
    ('DKK', '2025-04-15', 8.4120, 8.4205),
    ('DKK', '2025-01-21', 8.6010, 8.5990),
    ('DKK', '2024-09-10', 8.4120, 8.4180),
    ('DKK', '2024-05-02', 8.7730, 8.7750),
    ('DKK', '2023-12-12', 8.9360, 8.9310),
    ('PLN', '2025-02-11', 5.1080, 5.1012),
    ('PLN', '2024-10-08', 4.8820, 4.8901),
    ('PLN', '2024-06-17', 4.9930, 4.9950),
    ('PLN', '2024-01-23', 4.8820, 4.8790),
    ('PLN', '2023-07-04', 5.1080, 5.1066);
