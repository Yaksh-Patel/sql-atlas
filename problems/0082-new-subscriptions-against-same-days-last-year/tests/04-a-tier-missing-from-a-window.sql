-- name: A tier missing from a window
-- checks: Every plan gets a row: one with none this year (-100.0), one with none last year (growth NULL), and one with none in either window (0, 0, NULL) because its only subscriptions are older or later last year.
INSERT INTO plans VALUES
    ('premium',  4),
    ('basic',    1),
    ('standard', 2);

INSERT INTO subscriptions VALUES
    (410,  1, 'basic',    '2024-01-09 10:00:00'),
    (411,  2, 'basic',    '2024-04-30 21:00:00'),
    (412,  3, 'basic',    '2024-06-01 08:00:00'),
    (420,  4, 'premium',  '2025-02-12 12:00:00'),
    (421,  5, 'premium',  '2025-05-30 09:00:00'),
    (422,  6, 'premium',  '2025-06-02 14:25:00'),
    (430,  7, 'standard', '2023-04-04 10:00:00'),
    (431,  8, 'standard', '2024-06-03 00:00:00'),
    (432,  9, 'standard', '2024-09-15 10:00:00');
