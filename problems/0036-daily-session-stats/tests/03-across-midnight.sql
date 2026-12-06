-- name: Sessions across midnight
-- checks: A session that runs past midnight (and into a new month) is one session and belongs to the date it started; a session starting at exactly 00:00:00 belongs to the new date.
INSERT INTO events VALUES
    (301, 1, 'app_open',    'web',     '2024-08-31 23:40:00'),
    (302, 1, 'note_edit',   'web',     '2024-08-31 23:58:00'),
    (303, 1, 'note_edit',   'web',     '2024-09-01 00:20:00'),
    (304, 1, 'note_share',  'web',     '2024-09-01 00:45:00'),
    (305, 2, 'app_open',    'ios',     '2024-09-01 00:00:00'),
    (306, 2, 'app_open',    'ios',     '2024-09-01 10:00:00'),
    (307, 2, 'search',      'ios',     '2024-09-01 10:10:00'),
    (308, 3, 'app_open',    'android', '2024-08-31 23:59:59'),
    (309, 3, 'note_create', 'android', '2024-09-01 00:00:00');
