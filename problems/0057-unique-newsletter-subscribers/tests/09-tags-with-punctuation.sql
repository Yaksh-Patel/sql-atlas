-- name: Tags with dots, digits and hyphens
-- checks: Everything from the first + up to the @ goes, whatever the tag holds: a dot, a hyphen, an underscore or digits.
INSERT INTO newsletter_signups VALUES
    (1, 'ana@leafmail.example',                 'footer',   '2025-11-03 09:00:00'),
    (2, 'ana+spring.sale@leafmail.example',     'quiz',     '2025-11-04 10:00:00'),
    (3, 'Ana+black-friday_25@leafmail.example', 'popup',    '2025-11-05 11:00:00'),
    (4, 'ben+2025@post.example',                'checkout', '2025-11-05 12:00:00'),
    (5, 'ben@post.example',                     'popup',    '2025-11-06 08:30:00');
