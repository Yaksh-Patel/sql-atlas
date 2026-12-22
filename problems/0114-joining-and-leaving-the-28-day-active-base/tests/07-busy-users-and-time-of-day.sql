-- name: Busy users and time of day
-- checks: Many events a day and many active days still make one user. 08:15 to 21:40 twenty-eight dates later is no break; 23:55 to 00:05 twenty-nine dates later is; an event at exactly midnight belongs to the date that starts.
INSERT INTO events VALUES
    (2701, 71, 'note_edit', 'android', '2025-05-06 09:00:00'),
    (2706, 71, 'search', 'android', '2025-05-06 09:00:00'),
    (2711, 71, 'app_open', 'android', '2025-05-06 15:30:00'),
    (2702, 71, 'note_create', 'android', '2025-05-07 08:00:00'),
    (2707, 71, 'note_share', 'android', '2025-05-08 08:00:00'),
    (2712, 71, 'note_edit', 'android', '2025-05-12 08:00:00'),
    (2703, 72, 'note_share', 'web', '2025-04-15 08:15:00'),
    (2708, 72, 'note_edit', 'web', '2025-05-13 21:40:00'),
    (2713, 73, 'note_share', 'ios', '2025-04-16 23:55:00'),
    (2704, 73, 'note_edit', 'ios', '2025-05-15 00:05:00'),
    (2709, 74, 'note_share', 'android', '2025-04-21 00:00:00'),
    (2714, 75, 'note_create', 'web', '2025-04-20 23:59:59'),
    (2705, 76, 'app_open', 'ios', '2025-05-22 00:00:00'),
    (2710, 77, 'search', 'android', '2025-05-22 23:59:59');
