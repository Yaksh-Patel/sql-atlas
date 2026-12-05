-- name: Several records with no email
-- checks: Each record with a NULL email is a separate patient, including at a clinic where no record has an email.
INSERT INTO patients VALUES
    (1000, 2, NULL,                   '2024-08-01 09:00:00'),
    (1001, 2, NULL,                   '2024-08-01 09:15:00'),
    (1002, 2, 'kai.berg@example.com', '2024-08-02 10:00:00'),
    (1003, 2, NULL,                   '2024-08-05 11:30:00'),
    (1004, 3, NULL,                   '2024-08-06 14:45:00'),
    (1005, 3, NULL,                   '2024-08-07 16:00:00');
