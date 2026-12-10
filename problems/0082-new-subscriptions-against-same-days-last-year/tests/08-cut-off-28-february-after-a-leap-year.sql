-- name: Cut-off on 28 February, a leap year before
-- checks: When last year was the leap year and the cut-off is 28 February, last year's window ends with the whole of 28 February: its 29 February is left out.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (801,  1, 'basic',    '2025-02-28 10:00:00'),
    (802,  2, 'standard', '2025-02-11 07:00:00'),
    (803,  3, 'premium',  '2025-01-03 16:00:00'),
    (804,  4, 'premium',  '2025-02-27 20:00:00'),
    (811,  5, 'basic',    '2024-02-28 23:00:00'),
    (812,  6, 'basic',    '2024-02-29 00:00:00'),
    (813,  7, 'standard', '2024-02-29 12:00:00'),
    (814,  8, 'standard', '2024-02-28 10:00:01'),
    (815,  9, 'premium',  '2024-02-29 08:00:00'),
    (816, 10, 'premium',  '2024-01-22 09:00:00');
