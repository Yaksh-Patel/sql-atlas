-- name: Empty and all-spaces fields
-- checks: An optional field that is an empty string or only spaces is not filled: a record with three such fields has none filled and loses to an older record with one real field, and to a newer one with two.
INSERT INTO applicants VALUES
    (4001, 'Quinn Harlow',  'quinn.harlow@inbox.example', '',             '   ',                              ' ',  '2025-08-01 09:00:00'),
    (4002, 'Quinn Harlow',  'quinn.harlow@inbox.example', '07700 900555', NULL,                               NULL, '2025-08-11 09:00:00'),
    (4003, 'Rafe Okonjo',   'rafe.okonjo@mail.example',   '',             '',                                 '',   '2025-08-02 10:00:00'),
    (4004, 'Rafe Okonjo',   'rafe.okonjo@mail.example',   '07700 900666', 'https://files.example/cv/ro.pdf', NULL, '2025-08-20 10:00:00'),
    (4005, 'Rafe Okonjo',   'rafe.okonjo@mail.example',   NULL,           'https://files.example/cv/ro.pdf', NULL, '2025-08-05 10:00:00');
