-- name: The same week in other years
-- checks: Events on 10 to 16 June of 2023 and 2025 are outside the window.
INSERT INTO events VALUES
    (801, 1, 'web',     '2023-06-12 09:00:00'),
    (802, 2, 'ios',     '2023-06-15 21:30:00'),
    (803, 1, 'web',     '2024-06-11 08:10:00'),
    (804, 3, 'android', '2024-06-14 18:45:00'),
    (805, 3, 'android', '2025-06-10 07:00:00'),
    (806, 2, 'web',     '2025-06-16 23:00:00');
