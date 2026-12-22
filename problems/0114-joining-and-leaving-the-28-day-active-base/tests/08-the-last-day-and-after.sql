-- name: The last day and after
-- checks: Events late on 31 May count, a user last active on 3 May leaves on 31 May and one last active on 4 May does not leave in May. Events in June change nothing.
INSERT INTO events VALUES
    (2801, 81, 'note_edit', 'web', '2025-05-31 18:20:00'),
    (2808, 82, 'note_share', 'ios', '2025-05-31 00:00:00'),
    (2804, 83, 'note_create', 'android', '2025-05-03 10:00:00'),
    (2811, 84, 'app_open', 'web', '2025-05-04 10:00:00'),
    (2807, 85, 'search', 'ios', '2025-06-01 00:00:00'),
    (2803, 86, 'note_edit', 'android', '2025-04-28 10:00:00'),
    (2810, 86, 'search', 'android', '2025-06-10 10:00:00'),
    (2806, 87, 'note_edit', 'web', '2025-05-03 10:00:00'),
    (2802, 87, 'search', 'web', '2025-06-01 10:00:00'),
    (2809, 88, 'note_edit', 'ios', '2025-04-15 09:00:00'),
    (2805, 88, 'search', 'ios', '2025-05-31 23:59:59');
