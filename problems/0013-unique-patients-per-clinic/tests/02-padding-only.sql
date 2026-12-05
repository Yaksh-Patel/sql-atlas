-- name: Spaces only
-- checks: Emails that differ only by leading or trailing spaces belong to one patient.
INSERT INTO patients VALUES
    (1000, 4, 'oscar.bell@example.com',    '2025-01-06 09:00:00'),
    (1001, 4, '  oscar.bell@example.com',  '2025-02-14 10:30:00'),
    (1002, 4, 'oscar.bell@example.com ',   '2025-03-21 11:45:00'),
    (1003, 4, 'yuki.mori@example.org',     '2025-03-22 08:15:00'),
    (1004, 5, 'hana.s@example.net',        '2025-01-09 13:00:00'),
    (1005, 5, ' hana.s@example.net ',      '2025-04-30 14:20:00');
