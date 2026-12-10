-- name: Cut-off on 29 February
-- checks: With a 29 February cut-off, last year's window ends on 28 February (the whole day): 1 March last year does not count, though it is the same day of the year.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (601,  1, 'basic',    '2024-02-29 15:00:00'),
    (602,  2, 'basic',    '2024-02-29 09:00:00'),
    (603,  3, 'basic',    '2024-01-18 11:00:00'),
    (604,  4, 'standard', '2024-02-02 20:00:00'),
    (605,  5, 'premium',  '2024-02-28 23:30:00'),
    (611,  6, 'basic',    '2023-02-28 22:10:00'),
    (612,  7, 'basic',    '2023-03-01 00:00:00'),
    (613,  8, 'standard', '2023-03-01 09:30:00'),
    (614,  9, 'standard', '2023-02-14 10:00:00'),
    (615, 10, 'premium',  '2023-01-31 18:00:00'),
    (616, 11, 'premium',  '2023-03-01 16:00:00'),
    (617, 12, 'premium',  '2023-02-28 00:00:00');
