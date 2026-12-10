-- name: Sample
-- checks: The example from the statement: a group of three whose emails differ in case and spacing, a pair where an empty phone and an all-spaces link don't count as filled, a pair settled by filled fields alone, records with a NULL, empty or all-spaces email that match nothing, and people who applied once.
INSERT INTO applicants VALUES
    (1001, 'Ana Ruiz',       'ana.ruiz@postbox.example',     '07700 900123', NULL,                                NULL,                                 '2025-02-03 09:12:00'),
    (1002, 'Ben Okoro',      'ben.okoro@fastmail.example',   NULL,           'https://files.example/cv/bo.pdf',   NULL,                                 '2025-02-04 14:30:00'),
    (1003, 'Ana Ruiz',       ' Ana.Ruiz@Postbox.example',    '07700 900123', 'https://files.example/cv/ar.pdf',   NULL,                                 '2025-03-10 11:05:00'),
    (1004, 'Chidi Eze',      NULL,                           '07700 900456', NULL,                                NULL,                                 '2025-03-12 10:00:00'),
    (1005, 'Chidi Eze',      NULL,                           '07700 900456', 'https://files.example/cv/ce.pdf',   NULL,                                 '2025-03-19 15:20:00'),
    (1006, 'Dana Whitfield', '',                             NULL,           NULL,                                'https://portfolio.example/dana',     '2025-03-21 09:40:00'),
    (1007, 'Ellis Kerr',     '   ',                          '07700 900321', NULL,                                NULL,                                 '2025-03-25 13:15:00'),
    (1008, 'Farah Siddiqui', 'farah.s@inbox.example',        '',             'https://files.example/cv/fs.pdf',   '  ',                                 '2025-01-20 08:00:00'),
    (1009, 'Farah Siddiqui', 'FARAH.S@inbox.example',        '07700 900789', 'https://files.example/cv/fs2.pdf',  NULL,                                 '2025-04-02 16:45:00'),
    (1010, 'Gil Navarro',    'gil.navarro@postbox.example',  '07700 900654', NULL,                                'https://portfolio.example/gnavarro', '2025-04-07 12:30:00'),
    (1011, 'Ben Okoro',      'Ben.Okoro@fastmail.example',   NULL,           NULL,                                NULL,                                 '2025-04-15 18:05:00'),
    (1012, 'Ana Ruiz',       'ana.ruiz@postbox.example ',    NULL,           NULL,                                NULL,                                 '2025-05-22 07:55:00'),
    (1013, 'Hollis Grant',   'hollis.grant@mail.example',    '07700 900987', 'https://files.example/cv/hg.pdf',   NULL,                                 '2025-05-30 10:10:00');
