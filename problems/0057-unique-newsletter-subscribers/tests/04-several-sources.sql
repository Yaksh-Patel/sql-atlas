-- name: Several sources per subscriber
-- checks: A subscriber who signed up through several forms counts once, under the earliest; a source whose signups are all repeats gets no row.
INSERT INTO newsletter_signups VALUES
    (1, 'finn@post.example',          'popup',    '2025-07-10 09:00:00'),
    (2, 'finn@post.example',          'checkout', '2025-07-12 14:20:00'),
    (3, 'finn@post.example',          'quiz',     '2025-07-15 18:45:00'),
    (4, 'grace@inbox.example',        'footer',   '2025-07-11 08:30:00'),
    (5, 'grace@inbox.example',        'quiz',     '2025-07-11 08:45:00'),
    (6, 'grace@inbox.example',        'popup',    '2025-07-20 10:10:00'),
    (7, 'ivo@leafmail.example',       'popup',    '2025-07-13 12:00:00'),
    (8, 'ivo@leafmail.example',       'popup',    '2025-07-14 12:00:00'),
    (9, 'june@post.example',          'checkout', '2025-07-16 17:30:00'),
    (10, 'june@post.example',         'footer',   '2025-07-09 06:55:00');
