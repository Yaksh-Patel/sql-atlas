-- name: Sample
-- checks: The example data: the patient from the statement, a new patient seen twice on her first day, a break of 179 days, a long break with a no-show in it, a steady patient, and a visit after the last week.
INSERT INTO appointments VALUES
    (5031, 1001, 100, 'completed', '2024-07-10 16:00:00'),
    (5016, 1002, 101, 'completed', '2024-07-15 09:30:00'),
    (5049, 1003, 102, 'completed', '2024-03-04 11:00:00'),
    (5052, 1004, 103, 'completed', '2024-11-20 08:15:00'),
    (5028, 1003, 102, 'no_show', '2024-10-22 11:00:00'),
    (5001, 1004, 103, 'completed', '2024-12-18 08:15:00'),
    (5046, 1001, 100, 'completed', '2025-01-06 09:00:00'),
    (5043, 1005, 104, 'completed', '2025-01-07 10:00:00'),
    (5010, 1005, 104, 'completed', '2025-01-07 14:30:00'),
    (5019, 1001, 100, 'completed', '2025-01-09 09:00:00'),
    (5034, 1002, 101, 'completed', '2025-01-10 09:30:00'),
    (5040, 1004, 103, 'completed', '2025-01-15 08:15:00'),
    (5037, 1006, 105, 'cancelled', '2025-01-16 13:00:00'),
    (5022, 1003, 102, 'completed', '2025-02-04 11:00:00'),
    (5004, 1006, 105, 'completed', '2025-02-06 13:00:00'),
    (5025, 1005, 104, 'completed', '2025-02-07 10:00:00'),
    (5007, 1004, 103, 'completed', '2025-03-30 17:45:00'),
    (5013, 1007, 106, 'completed', '2025-04-02 12:00:00');
