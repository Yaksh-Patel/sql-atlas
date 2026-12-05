-- name: New Year
-- checks: A streak continues from 31 December into 1 January.
INSERT INTO events VALUES
    (301, 1, 'app_open',    'web', '2023-12-30 11:00:00'),
    (302, 1, 'app_open',    'web', '2023-12-31 23:30:00'),
    (303, 1, 'app_open',    'web', '2024-01-01 00:30:00'),
    (304, 1, 'note_create', 'web', '2024-01-02 14:00:00'),
    (305, 2, 'app_open',    'ios', '2024-06-01 12:00:00'),
    (306, 2, 'app_open',    'ios', '2024-12-31 18:00:00'),
    (307, 2, 'app_open',    'ios', '2025-01-01 09:00:00');
