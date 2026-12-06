-- name: Exactly 30 minutes
-- checks: A gap of exactly 30 minutes keeps the session going; 30 minutes and 1 second starts a new one. A chain of 30-minute gaps is one long session.
INSERT INTO events VALUES
    (201, 1, 'app_open',    'web',     '2024-07-02 10:00:00'),
    (202, 1, 'note_edit',   'web',     '2024-07-02 10:30:00'),
    (203, 1, 'app_open',    'web',     '2024-07-02 11:00:01'),
    (204, 1, 'search',      'web',     '2024-07-02 11:29:59'),
    (205, 2, 'app_open',    'ios',     '2024-07-02 15:00:00'),
    (206, 2, 'note_create', 'ios',     '2024-07-02 15:30:00'),
    (207, 2, 'note_edit',   'ios',     '2024-07-02 16:00:00'),
    (208, 2, 'note_share',  'ios',     '2024-07-02 16:30:00'),
    (209, 3, 'app_open',    'android', '2024-07-02 18:00:00'),
    (210, 3, 'app_open',    'android', '2024-07-02 18:30:01');
