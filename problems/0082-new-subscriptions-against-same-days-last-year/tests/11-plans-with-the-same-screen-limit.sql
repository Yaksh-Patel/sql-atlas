-- name: Plans with the same screen limit
-- checks: Two plans allow 2 screens, so they are ordered by plan: duo before standard, although standard was added to plans first.
INSERT INTO plans VALUES
    ('standard', 2),
    ('basic',    1),
    ('duo',      2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (1101, 21, 'premium',  '2024-01-03 09:00:00'),
    (1102, 22, 'duo',      '2024-02-10 19:30:00'),
    (1103, 23, 'standard', '2024-03-05 12:00:00'),
    (1104, 24, 'standard', '2024-03-18 08:45:00'),
    (1105, 25, 'duo',      '2025-01-15 20:10:00'),
    (1106, 26, 'standard', '2025-02-20 07:00:00'),
    (1107, 27, 'duo',      '2025-03-02 16:40:00'),
    (1108, 28, 'basic',    '2025-03-20 18:00:00');
