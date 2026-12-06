-- name: Year end and row order
-- checks: Rows are ordered by session_date, even though events arrive out of order; a session from 31 December into 1 January belongs to 31 December.
INSERT INTO events VALUES
    (801, 2, 'app_open',    'web',     '2025-01-01 09:00:00'),
    (802, 2, 'note_edit',   'web',     '2025-01-01 09:15:00'),
    (803, 1, 'note_edit',   'ios',     '2025-01-01 00:05:00'),
    (804, 1, 'app_open',    'ios',     '2024-12-31 23:50:00'),
    (805, 1, 'search',      'ios',     '2025-01-01 00:30:00'),
    (806, 3, 'app_open',    'android', '2024-12-30 17:00:00'),
    (807, 3, 'app_open',    'android', '2025-01-01 21:00:00'),
    (808, 1, 'app_open',    'web',     '2024-12-30 08:00:00'),
    (809, 1, 'note_edit',   'web',     '2024-12-30 08:40:00');
