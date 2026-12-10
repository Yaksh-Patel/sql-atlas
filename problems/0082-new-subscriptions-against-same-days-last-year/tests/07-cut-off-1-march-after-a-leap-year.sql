-- name: Cut-off on 1 March, a leap year before
-- checks: When last year was the leap year and the cut-off is 1 March, last year's window runs to 1 March, so 29 February and the whole of 1 March last year both count.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (701,  1, 'basic',    '2025-03-01 11:00:00'),
    (702,  2, 'basic',    '2025-02-28 17:00:00'),
    (703,  3, 'standard', '2025-01-09 08:00:00'),
    (704,  4, 'premium',  '2025-02-20 21:00:00'),
    (711,  5, 'basic',    '2024-02-29 10:00:00'),
    (712,  6, 'basic',    '2024-03-01 18:00:00'),
    (713,  7, 'standard', '2024-03-01 09:00:00'),
    (714,  8, 'standard', '2024-02-29 23:59:59'),
    (715,  9, 'standard', '2024-03-02 00:00:00'),
    (716, 10, 'premium',  '2024-02-03 12:00:00'),
    (717, 11, 'premium',  '2024-03-01 13:00:00');
