-- name: Letter case only
-- checks: Emails that differ only in capital letters belong to one patient.
INSERT INTO patients VALUES
    (1000, 1, 'Rafael.Costa@Example.com', '2023-09-04 09:30:00'),
    (1001, 1, 'rafael.costa@example.com', '2023-10-12 10:10:00'),
    (1002, 1, 'RAFAEL.COSTA@EXAMPLE.COM', '2023-11-20 15:40:00'),
    (1003, 1, 'nell.ward@example.org',    '2023-12-01 12:00:00'),
    (1004, 2, 'Nell.Ward@example.org',    '2023-12-02 12:00:00');
