-- name: Order-date boundaries
-- checks: Orders at midnight on 2 January and at any time on 2 April are in the window; one second before 2 January or midnight on 3 April is not; no orders at all is not.
INSERT INTO customers VALUES
    (5101, 'nadia.f@post.example',     'GB', false, true, NULL, '2026-01-02 00:00:00'),
    (5102, 'otto.g@inbox.example',     'GB', false, true, NULL, '2026-01-01 23:59:59'),
    (5103, 'pia.h@leafmail.example',   'IE', false, true, NULL, '2026-04-02 00:00:00'),
    (5104, 'raj.n@post.example',       'GB', false, true, NULL, '2026-04-02 23:59:59'),
    (5105, 'sofia.t@inbox.example',    'GB', false, true, NULL, '2026-04-03 00:00:00'),
    (5106, 'theo.u@leafmail.example',  'IE', false, true, NULL, NULL),
    (5107, 'uma.j@post.example',       'GB', false, true, NULL, '2026-03-01 12:00:00'),
    (5108, 'vic.e@inbox.example',      'GB', false, true, NULL, '2025-12-15 10:30:00'),
    (5109, 'wren.y@leafmail.example',  'GB', false, true, NULL, '2026-04-02 09:10:00');
INSERT INTO suppression_list VALUES
    (11, 5107, 'bounced', '2026-03-20 07:00:00');
