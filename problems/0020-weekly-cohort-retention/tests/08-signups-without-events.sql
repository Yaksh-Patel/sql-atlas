-- name: Signups without events
-- checks: Users with no events at all still count in their cohort's size; a cohort made only of them has 0 retained.
INSERT INTO users VALUES
    (81, '2024-08-05 09:00:00'),
    (82, '2024-08-06 10:00:00'),
    (83, '2024-08-09 11:00:00'),
    (84, '2024-08-13 12:00:00');
INSERT INTO events VALUES
    (801, 81, 'app_open',    '2024-08-14 08:00:00');
