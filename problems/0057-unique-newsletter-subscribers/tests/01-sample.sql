-- name: Sample
-- checks: The example from the statement: case, padding and +tag variants of one address, a dotted address that stays separate, one local part at two domains, and NULL, empty and all-space emails.
INSERT INTO newsletter_signups VALUES
    (1,  'ana@leafmail.example',         'footer',   '2025-03-01 09:12:00'),
    (2,  '   ',                          'checkout', '2025-03-01 08:05:00'),
    (3,  ' tom.h@post.example',          'popup',    '2025-03-02 10:00:00'),
    (4,  NULL,                           'popup',    '2025-03-02 13:41:00'),
    (5,  'priya+garden@inbox.example',   'quiz',     '2025-03-03 11:20:00'),
    (6,  'Ana+Deals@leafmail.example',   'checkout', '2025-03-04 18:33:00'),
    (7,  'tom.h@post.example',           'footer',   '2025-03-05 07:48:00'),
    (8,  'tomh@post.example',            'footer',   '2025-03-06 21:02:00'),
    (9,  'PRIYA@inbox.example',          'popup',    '2025-03-07 12:15:00'),
    (10, 'li.wei@leafmail.example',      'checkout', '2025-03-08 16:27:00'),
    (11, 'Li.Wei@LeafMail.example ',     'checkout', '2025-03-09 09:59:00'),
    (12, 'sam+news@post.example',        'popup',    '2025-03-09 14:30:00'),
    (13, 'sam+news@inbox.example',       'footer',   '2025-03-10 19:44:00'),
    (14, '',                             'footer',   '2025-03-11 08:00:00');
