-- name: Blank emails
-- checks: NULL, empty and all-space emails are left out, even when they are the earliest signups and when a source has nothing else.
INSERT INTO newsletter_signups VALUES
    (1, NULL,                      'quiz',     '2025-08-01 08:00:00'),
    (2, '',                        'footer',   '2025-08-01 08:05:00'),
    (3, '    ',                    'popup',    '2025-08-01 08:10:00'),
    (4, 'kofi@inbox.example',      'footer',   '2025-08-02 09:40:00'),
    (5, 'lena@post.example',       'popup',    '2025-08-02 11:25:00'),
    (6, ' ',                       'checkout', '2025-08-03 15:00:00'),
    (7, 'kofi@inbox.example',      'popup',    '2025-08-04 13:35:00'),
    (8, NULL,                      'footer',   '2025-08-05 20:20:00'),
    (9, 'milo@leafmail.example',   'footer',   '2025-08-06 10:05:00');
