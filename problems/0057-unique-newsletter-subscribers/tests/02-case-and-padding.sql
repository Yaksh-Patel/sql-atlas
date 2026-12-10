-- name: Case and padding
-- checks: The same address typed in upper or mixed case, or with spaces before or after it, is one subscriber; lower-casing and trimming are both needed.
INSERT INTO newsletter_signups VALUES
    (1, 'MAEVE.O@inbox.example',      'popup',    '2025-05-02 08:10:00'),
    (2, 'maeve.o@inbox.example',      'checkout', '2025-05-03 12:00:00'),
    (3, 'Maeve.O@Inbox.Example',      'footer',   '2025-05-04 17:25:00'),
    (4, 'raj@post.example  ',         'footer',   '2025-05-02 09:30:00'),
    (5, 'raj@post.example',           'checkout', '2025-05-05 11:45:00'),
    (6, '  raj@post.example',         'quiz',     '2025-05-06 20:15:00'),
    (7, 'oliver@leafmail.example',    'checkout', '2025-05-03 07:05:00'),
    (8, 'hana@leafmail.example',      'quiz',     '2025-05-07 13:50:00');
