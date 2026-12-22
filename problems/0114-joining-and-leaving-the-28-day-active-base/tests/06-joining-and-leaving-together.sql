-- name: Joining and leaving on one day
-- checks: On some days one user joins as another leaves, so the total does not move but both counts are 1; on another, two join and one leaves.
INSERT INTO events VALUES
    (2601, 61, 'note_edit', 'ios', '2025-04-12 10:00:00'),
    (2608, 62, 'note_share', 'android', '2025-05-10 10:00:00'),
    (2606, 63, 'note_create', 'web', '2025-04-20 10:00:00'),
    (2604, 64, 'app_open', 'ios', '2025-05-18 10:00:00'),
    (2602, 65, 'search', 'android', '2025-05-18 11:00:00'),
    (2609, 66, 'note_edit', 'web', '2025-04-25 10:00:00'),
    (2607, 67, 'note_share', 'ios', '2024-12-25 10:00:00'),
    (2605, 67, 'note_edit', 'ios', '2025-05-23 10:00:00'),
    (2603, 68, 'note_share', 'android', '2025-05-05 10:00:00');
