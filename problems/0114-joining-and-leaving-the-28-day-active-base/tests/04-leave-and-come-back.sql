-- name: Leaving and coming back
-- checks: Users who leave in May and join again later in May, a user back after months away, one with three separate stays, and one who joins on 1 May and leaves on 29 May.
INSERT INTO events VALUES
    (2401, 41, 'note_edit', 'android', '2025-04-05 10:00:00'),
    (2408, 41, 'search', 'android', '2025-05-20 10:00:00'),
    (2402, 42, 'note_edit', 'web', '2025-04-08 11:00:00'),
    (2409, 42, 'search', 'web', '2025-05-08 11:00:00'),
    (2403, 43, 'note_edit', 'ios', '2025-01-10 09:00:00'),
    (2410, 43, 'search', 'ios', '2025-05-15 09:00:00'),
    (2404, 44, 'note_edit', 'android', '2025-02-01 09:00:00'),
    (2411, 44, 'search', 'android', '2025-03-10 09:00:00'),
    (2405, 44, 'app_open', 'android', '2025-04-09 09:00:00'),
    (2412, 44, 'note_create', 'android', '2025-05-25 09:00:00'),
    (2406, 45, 'app_open', 'web', '2025-05-01 14:00:00'),
    (2413, 46, 'search', 'ios', '2025-05-02 14:00:00'),
    (2407, 46, 'app_open', 'ios', '2025-05-31 14:00:00');
