-- name: Marketing consent
-- checks: Only marketing_opt_in = true qualifies; false (said no) and NULL (never asked) are both left out.
INSERT INTO customers VALUES
    (5401, 'quin.a@post.example',      'GB', false, true,  NULL, '2026-02-03 09:30:00'),
    (5402, 'rae.b@inbox.example',      'GB', false, NULL,  NULL, '2026-02-04 10:30:00'),
    (5403, 'sid.c@leafmail.example',   'IE', false, false, NULL, '2026-02-05 11:30:00'),
    (5404, 'tia.d@post.example',       'GB', true,  NULL,  NULL, '2026-02-06 12:30:00'),
    (5405, 'ugo.e@inbox.example',      'IE', false, true,  NULL, '2026-02-07 13:30:00'),
    (5406, 'val.f@leafmail.example',   'US', true,  false, NULL, '2026-02-08 14:30:00'),
    (5407, 'wim.g@post.example',       'GB', false, NULL,  NULL, '2026-02-09 15:30:00');
INSERT INTO suppression_list VALUES
    (41, 5405, 'bounced', '2026-03-03 03:00:00');
