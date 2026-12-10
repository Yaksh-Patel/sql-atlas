-- name: Sample
-- checks: The example from the statement: a VIP abroad, an order late on the last day of the window, an unsubscribe dated after the report, a customer never asked about marketing, and a suppression row with no customer.
INSERT INTO customers VALUES
    (5001, 'ana.k@leafmail.example',  'GB', true,  true,  NULL,                  '2026-02-14 10:22:00'),
    (5002, 'ben.o@post.example',      'IE', false, true,  NULL,                  '2026-03-30 19:05:00'),
    (5003, 'cara.m@inbox.example',    'GB', false, true,  NULL,                  '2026-05-20 13:40:00'),
    (5004, 'dev.p@post.example',      'DE', true,  true,  NULL,                  '2026-01-18 08:15:00'),
    (5005, 'eli.r@leafmail.example',  'FR', false, true,  NULL,                  '2026-02-02 17:30:00'),
    (5006, 'finn.c@inbox.example',    'GB', false, NULL,  NULL,                  '2026-03-03 12:00:00'),
    (5007, 'grace.l@post.example',    'GB', false, true,  '2026-05-11 08:00:00', '2026-02-27 21:10:00'),
    (5008, 'hana.s@leafmail.example', 'IE', false, true,  '2026-07-03 14:20:00', '2026-01-25 09:45:00'),
    (5009, 'ivo.b@inbox.example',     'GB', false, true,  NULL,                  '2026-03-12 15:05:00'),
    (5010, 'june.w@post.example',     'GB', false, false, NULL,                  '2026-02-08 11:25:00'),
    (5011, 'kofi.a@inbox.example',    'GB', false, true,  NULL,                  NULL),
    (5012, 'lena.v@leafmail.example', 'NL', true,  true,  NULL,                  '2025-11-30 18:50:00'),
    (5013, 'milo.d@post.example',     'GB', true,  true,  NULL,                  '2026-04-02 16:45:00');
INSERT INTO suppression_list VALUES
    (1, 5009, 'complaint',     '2026-04-20 10:00:00'),
    (2, NULL, 'complaint',     '2026-05-02 09:30:00'),
    (3, 5005, 'bounced',       '2026-03-15 06:12:00'),
    (4, 5003, 'legal_request', '2026-06-01 14:00:00');
