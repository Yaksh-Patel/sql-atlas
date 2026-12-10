-- name: One subscriber, many spellings
-- checks: Padding, capitals and a +tag all at once still give one subscriber; a near-miss with a dot or another domain is a different subscriber.
INSERT INTO newsletter_signups VALUES
    (1, '  Sofia+Spring@Leafmail.example ', 'quiz',     '2025-10-01 10:00:00'),
    (2, 'SOFIA@LEAFMAIL.EXAMPLE',           'checkout', '2025-10-02 11:00:00'),
    (3, 'sofia+bulbs@leafmail.example',     'popup',    '2025-10-03 12:00:00'),
    (4, 'so.fia@leafmail.example',          'footer',   '2025-10-04 13:00:00'),
    (5, 'sofia+news@inbox.example',         'popup',    '2025-10-05 14:00:00'),
    (6, ' theo+X@post.example',             'footer',   '2025-10-01 09:00:00'),
    (7, 'Theo@Post.example',                'quiz',     '2025-10-06 15:00:00'),
    (8, 'uma@post.example',                 'checkout', '2025-10-07 16:00:00');
