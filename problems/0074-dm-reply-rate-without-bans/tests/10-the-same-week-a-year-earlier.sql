-- name: The same week a year earlier
-- checks: Messages from 6 to 10 May 2024 (the same dates, and the same ISO week number, a year earlier) are outside the week and give no rows.
INSERT INTO users VALUES
    (4701, 'orchard_oona', NULL),
    (4702, 'kiln_kasper',  NULL),
    (4703, 'reed_rafaela', NULL);
INSERT INTO direct_messages VALUES
    (1107001, 4701, 4702, '2024-05-06 10:00:00', NULL),
    (1107002, 4702, 4701, '2024-05-06 10:20:00', 1107001),
    (1107003, 4703, 4701, '2024-05-08 18:45:00', NULL),
    (1107004, 4701, 4703, '2024-05-10 08:05:00', 1107003),
    (1107005, 4701, 4702, '2025-05-06 09:30:00', NULL),
    (1107006, 4702, 4701, '2025-05-06 09:50:00', 1107005),
    (1107007, 4703, 4702, '2025-05-08 21:15:00', NULL);
