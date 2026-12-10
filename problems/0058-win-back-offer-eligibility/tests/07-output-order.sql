-- name: Output order
-- checks: Customers stored out of id order must come back sorted by customer_id; an empty suppression list removes nobody.
INSERT INTO customers VALUES
    (5617, 'ed.a@post.example',        'GB', false, true, NULL, '2026-03-05 09:00:00'),
    (5603, 'flo.b@inbox.example',      'IE', false, true, NULL, '2026-01-15 14:20:00'),
    (5650, 'gus.c@leafmail.example',   'GB', true,  true, NULL, '2026-02-25 08:10:00'),
    (5609, 'hal.d@post.example',       'FR', true,  true, NULL, '2026-03-30 17:45:00'),
    (5641, 'ines.e@inbox.example',     'GB', false, true, NULL, '2026-02-12 11:00:00'),
    (5601, 'jay.f@leafmail.example',   'GB', false, true, NULL, '2026-01-04 06:30:00'),
    (5622, 'kit.g@post.example',       'US', false, true, NULL, '2026-02-02 19:00:00'),
    (5633, 'leo.h@inbox.example',      'IE', false, true, NULL, '2026-04-01 22:15:00');
