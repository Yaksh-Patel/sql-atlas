-- name: Case and stray spaces
-- checks: Emails that differ only in capitals and in leading or trailing spaces belong to one person; an email with a different character in the middle doesn't.
INSERT INTO applicants VALUES
    (2001, 'Ivo Marchetti',   'Ivo.Marchetti@Postbox.example',  '07700 900111', NULL,                               NULL, '2025-06-02 09:00:00'),
    (2002, 'Ivo Marchetti',   '  ivo.marchetti@postbox.example', '07700 900111', 'https://files.example/cv/im.pdf', NULL, '2025-06-09 10:30:00'),
    (2003, 'Juno Achebe',     'juno.achebe@inbox.example',      NULL,           NULL,                               NULL, '2025-06-03 11:45:00'),
    (2004, 'Juno Achebe',     'JUNO.ACHEBE@INBOX.EXAMPLE   ',   NULL,           NULL,                               NULL, '2025-06-01 08:15:00'),
    (2005, 'Kit Lowery',      'kit.lowery@mail.example',        '07700 900222', NULL,                               NULL, '2025-06-04 14:00:00'),
    (2006, 'Kit Lowery',      'kit_lowery@mail.example',        '07700 900222', 'https://files.example/cv/kl.pdf', NULL, '2025-06-05 15:20:00');
