-- name: Sign-ups at the same moment
-- checks: Every row is a subscription: two viewers starting the same plan in the same second are two, and a viewer who starts the same plan twice in one day has two.
INSERT INTO plans VALUES
    ('basic',    1),
    ('standard', 2),
    ('premium',  4);

INSERT INTO subscriptions VALUES
    (1201, 31, 'basic',    '2024-01-10 12:00:00'),
    (1202, 32, 'basic',    '2024-01-10 12:00:00'),
    (1203, 33, 'standard', '2024-02-05 09:30:00'),
    (1204, 34, 'basic',    '2025-01-20 18:00:00'),
    (1205, 35, 'standard', '2025-02-01 08:00:00'),
    (1206, 36, 'standard', '2025-02-01 08:00:00'),
    (1207, 37, 'premium',  '2025-03-01 10:00:00'),
    (1208, 37, 'premium',  '2025-03-01 21:00:00');
