-- name: Cut-off on 1 January
-- checks: A cut-off on New Year's Day compares one day with one day; 31 December just before it belongs to neither window.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (901,  1, 'basic',    '2025-01-01 00:00:00'),
    (902,  2, 'basic',    '2025-01-01 09:00:00'),
    (903,  3, 'premium',  '2025-01-01 04:30:00'),
    (904,  4, 'standard', '2024-12-31 23:59:59'),
    (905,  5, 'basic',    '2024-12-31 12:00:00'),
    (911,  6, 'basic',    '2024-01-01 17:00:00'),
    (912,  7, 'standard', '2024-01-01 00:00:00'),
    (913,  8, 'standard', '2024-01-02 00:00:00'),
    (914,  9, 'premium',  '2024-01-01 08:59:59'),
    (915, 10, 'premium',  '2024-06-15 10:00:00'),
    (916, 11, 'basic',    '2023-12-31 23:00:00');
