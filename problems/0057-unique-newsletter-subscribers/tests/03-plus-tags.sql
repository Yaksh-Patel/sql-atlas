-- name: Plus tags
-- checks: Only the +tag before the @ is removed and the domain is kept: ana+deals@ and ana@ at one domain are one subscriber, ana+… at two domains are two, and a second + is part of the tag.
INSERT INTO newsletter_signups VALUES
    (1, 'ana@leafmail.example',          'footer',   '2025-06-01 09:00:00'),
    (2, 'ana+deals@leafmail.example',    'checkout', '2025-06-02 10:30:00'),
    (3, 'ana+news@inbox.example',        'popup',    '2025-06-02 11:15:00'),
    (4, 'ana+promo+june@post.example',   'quiz',     '2025-06-03 16:40:00'),
    (5, 'ana@post.example',              'footer',   '2025-06-04 08:20:00'),
    (6, 'ben+@inbox.example',            'popup',    '2025-06-04 19:05:00'),
    (7, 'ben@inbox.example',             'checkout', '2025-06-05 12:55:00'),
    (8, 'cara+herbs@leafmail.example',   'quiz',     '2025-06-06 07:35:00'),
    (9, 'cara+roses@leafmail.example',   'popup',    '2025-06-07 14:10:00');
