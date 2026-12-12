-- name: Empty and all-spaces emails
-- checks: An email that is empty or only spaces counts as no email: each such record is a patient of its own, never merged with another blank one.
INSERT INTO patients VALUES
    (1000, 6, '',                        '2025-03-03 09:00:00'),
    (1001, 6, 'Ada.Quinn@example.com',   '2025-03-03 09:15:00'),
    (1002, 6, '   ',                     '2025-03-04 10:30:00'),
    (1003, 6, '',                        '2025-03-05 11:00:00'),
    (1004, 6, ' ada.quinn@example.com',  '2025-03-06 14:45:00'),
    (1005, 6, ' ',                       '2025-03-07 08:30:00'),
    (1006, 6, NULL,                      '2025-03-07 08:45:00'),
    (1007, 6, 'zoe.lim@example.org',     '2025-03-10 16:00:00'),
    (1008, 7, ' ',                       '2025-03-11 09:30:00'),
    (1009, 7, 'omar.haddad@example.net', '2025-03-12 13:15:00');
