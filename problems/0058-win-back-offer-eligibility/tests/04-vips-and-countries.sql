-- name: VIPs and countries
-- checks: VIPs qualify in any country but must still meet every other condition; non-VIPs qualify only in GB or IE, and only when not suppressed.
INSERT INTO customers VALUES
    (5308, 'hal.b@inbox.example',      'GB', true,  true, NULL,                  '2026-03-02 10:00:00'),
    (5301, 'ida.c@post.example',       'US', true,  true, NULL,                  '2026-02-20 13:30:00'),
    (5306, 'jon.d@leafmail.example',   'NL', false, true, NULL,                  '2026-03-15 09:00:00'),
    (5302, 'kai.e@inbox.example',      'DE', true,  true, NULL,                  '2025-10-04 18:20:00'),
    (5304, 'lia.f@post.example',       'GB', false, true, NULL,                  '2026-01-22 07:40:00'),
    (5303, 'max.g@leafmail.example',   'FR', true,  NULL, NULL,                  '2026-02-26 12:15:00'),
    (5305, 'noa.h@inbox.example',      'IE', false, true, NULL,                  '2026-03-27 20:05:00'),
    (5307, 'oli.i@post.example',       'BE', true,  true, '2026-04-30 11:00:00', '2026-02-01 15:50:00'),
    (5309, 'pam.j@leafmail.example',   'DE', true,  true, NULL,                  '2026-01-06 08:00:00');
INSERT INTO suppression_list VALUES
    (31, 5304, 'complaint', '2026-02-10 10:00:00'),
    (32, 5308, 'bounced',   '2026-04-01 16:20:00');
