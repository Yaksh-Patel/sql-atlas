-- name: Clinics with a single record
-- checks: A clinic whose only record has no email still has 1 patient, not 0.
INSERT INTO patients VALUES
    (1000, 7, NULL,                      '2023-04-03 10:00:00'),
    (1001, 8, 'farah.haddad@example.net', '2023-04-04 11:00:00');
