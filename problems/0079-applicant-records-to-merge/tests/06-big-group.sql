-- name: One person, five records
-- checks: Five records for one person; the survivor is neither the oldest nor the lowest id, and every other record, older and newer, merges into it.
INSERT INTO applicants VALUES
    (6001, 'Uma Castellanos', 'uma.c@inbox.example',   '07700 900999', NULL,                                NULL,                              '2025-03-01 09:00:00'),
    (6002, 'Uma Castellanos', 'Uma.C@inbox.example',   NULL,           'https://files.example/cv/uc.pdf',   NULL,                              '2025-02-01 09:00:00'),
    (6003, 'Uma Castellanos', 'uma.c@inbox.example ',  '07700 900999', 'https://files.example/cv/uc2.pdf',  NULL,                              '2025-05-14 09:00:00'),
    (6004, 'Uma Castellanos', 'UMA.C@INBOX.EXAMPLE',   '07700 900999', NULL,                                'https://portfolio.example/umac',  '2025-04-02 09:00:00'),
    (6005, 'Uma Castellanos', 'uma.c@inbox.example',   NULL,           NULL,                                NULL,                              '2025-01-15 09:00:00'),
    (6006, 'Vida Fernsby',    'vida.fernsby@mail.example', NULL,       NULL,                                NULL,                              '2025-04-20 09:00:00');
