-- name: Same-moment signups
-- checks: Two signups by one subscriber at the same timestamp: the lower signup_id decides the first source, and the subscriber counts once.
INSERT INTO newsletter_signups VALUES
    (21, 'nadia+popup@post.example',  'popup',    '2025-09-03 12:00:00'),
    (14, 'Nadia@post.example',        'checkout', '2025-09-03 12:00:00'),
    (30, 'nadia@post.example',        'footer',   '2025-09-04 09:00:00'),
    (17, 'otto@inbox.example',        'quiz',     '2025-09-05 18:30:00'),
    (12, ' otto@inbox.example',       'footer',   '2025-09-05 18:30:00'),
    (25, 'pia@leafmail.example',      'popup',    '2025-09-06 07:15:00'),
    (26, 'pia@leafmail.example',      'quiz',     '2025-09-06 07:15:00'),
    (19, 'rui@post.example',          'checkout', '2025-09-02 22:40:00');
