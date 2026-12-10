-- name: Unsubscribe dates
-- checks: Never unsubscribed (NULL) qualifies; unsubscribed before 2026-07-01 00:00:00 does not; at that exact moment or later still qualifies.
INSERT INTO customers VALUES
    (5501, 'xan.a@inbox.example',      'GB', false, true, NULL,                  '2026-03-10 10:00:00'),
    (5502, 'yas.b@post.example',       'GB', false, true, '2026-06-30 23:59:59', '2026-03-11 10:00:00'),
    (5503, 'zoe.c@leafmail.example',   'IE', false, true, '2026-07-01 00:00:00', '2026-03-12 10:00:00'),
    (5504, 'amy.d@inbox.example',      'GB', false, true, '2026-07-04 09:15:00', '2026-03-13 10:00:00'),
    (5505, 'bob.e@post.example',       'GB', false, true, '2026-02-10 08:00:00', '2026-03-14 10:00:00'),
    (5506, 'cy.f@leafmail.example',    'IE', true,  true, '2025-12-01 17:00:00', '2026-03-15 10:00:00'),
    (5507, 'di.g@inbox.example',       'GB', false, true, NULL,                  '2026-03-16 10:00:00');
INSERT INTO suppression_list VALUES
    (51, 5507, 'legal_request', '2026-06-15 10:00:00');
