-- name: Sample
-- checks: The example data: a user who leaves on 8 May and is back on 9 May, one back exactly 28 days later who never leaves, one who leaves on 1 May, one who had already gone, a new user, a return after a long break, and quiet days.
INSERT INTO events VALUES
    (2101, 11, 'note_edit', 'android', '2025-04-10 09:20:00'),
    (2108, 11, 'search', 'android', '2025-05-09 18:05:00'),
    (2115, 12, 'note_edit', 'web', '2025-04-12 08:40:00'),
    (2106, 12, 'search', 'web', '2025-05-10 21:15:00'),
    (2113, 13, 'note_edit', 'ios', '2025-05-03 10:00:00'),
    (2104, 13, 'search', 'ios', '2025-05-03 10:25:00'),
    (2111, 13, 'app_open', 'ios', '2025-05-19 16:30:00'),
    (2102, 14, 'search', 'android', '2025-04-02 12:10:00'),
    (2109, 15, 'note_edit', 'web', '2025-04-04 07:55:00'),
    (2116, 15, 'search', 'web', '2025-04-18 19:45:00'),
    (2107, 16, 'note_edit', 'ios', '2025-03-01 11:30:00'),
    (2114, 16, 'search', 'ios', '2025-05-22 09:05:00'),
    (2105, 17, 'note_edit', 'android', '2025-04-20 14:20:00'),
    (2112, 17, 'search', 'android', '2025-05-05 13:10:00'),
    (2103, 17, 'app_open', 'android', '2025-05-30 22:40:00'),
    (2110, 18, 'search', 'web', '2025-04-03 15:00:00');
