-- name: NULL in the suppression list
-- checks: Two suppression rows have no customer_id; a NOT IN over the list would then return nobody, while matched rows still suppress their customers, even one added after 1 July 2026.
INSERT INTO customers VALUES
    (5201, 'abe.r@inbox.example',      'GB', false, true, NULL, '2026-02-11 14:00:00'),
    (5202, 'bea.l@post.example',       'IE', false, true, NULL, '2026-03-21 08:30:00'),
    (5203, 'cal.m@leafmail.example',   'GB', false, true, NULL, '2026-01-29 19:45:00'),
    (5204, 'dot.s@inbox.example',      'GB', true,  true, NULL, '2026-02-05 11:20:00'),
    (5205, 'eve.k@post.example',       'US', true,  true, NULL, '2026-03-08 16:00:00'),
    (5206, 'fay.o@leafmail.example',   'GB', false, true, NULL, '2026-01-10 10:10:00'),
    (5207, 'gus.t@post.example',       'GB', false, true, NULL, '2026-02-20 10:00:00');
INSERT INTO suppression_list VALUES
    (21, NULL, 'complaint',     '2026-02-14 12:00:00'),
    (22, 5203, 'bounced',       '2026-03-01 09:00:00'),
    (23, NULL, 'legal_request', '2026-04-22 15:30:00'),
    (24, 5205, 'complaint',     '2026-05-05 08:45:00'),
    (25, 5205, 'bounced',       '2026-05-06 08:45:00'),
    (26, 5207, 'complaint',     '2026-07-02 09:00:00');
