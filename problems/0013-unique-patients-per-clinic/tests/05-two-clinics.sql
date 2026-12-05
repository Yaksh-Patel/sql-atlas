-- name: One person at two clinics
-- checks: Matching is within a clinic: a person counts once at each clinic they registered at, whatever the case and spacing.
INSERT INTO patients VALUES
    (1000, 1, ' Ivy.Chen@example.com',  '2025-05-02 09:30:00'),
    (1001, 1, 'ivy.chen@example.com',   '2025-05-20 10:45:00'),
    (1002, 2, 'IVY.CHEN@example.com ',  '2025-06-11 14:00:00'),
    (1003, 2, 'Ivy.chen@example.com',   '2025-07-08 15:15:00'),
    (1004, 2, 'luca.marin@example.org', '2025-07-09 08:30:00');
