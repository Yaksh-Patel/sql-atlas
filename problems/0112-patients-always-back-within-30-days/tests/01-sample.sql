-- name: Sample
-- checks: The example data: gaps of exactly 30 days with the time of day running later, one 45-day gap after short ones, a 31-day gap, a single visit, a no-show between two visits 50 days apart, two visits on one day, and a cancelled and a future booking that don't count.
INSERT INTO appointments VALUES
    (5003, 1001, 101, 'completed', '2025-03-03 09:00:00'),
    (5021, 1001, 101, 'completed', '2025-04-02 16:30:00'),
    (5040, 1001, 104, 'completed', '2025-05-02 08:15:00'),
    (5004, 1002, 102, 'completed', '2025-03-03 10:15:00'),
    (5007, 1002, 102, 'completed', '2025-03-08 11:00:00'),
    (5012, 1002, 102, 'completed', '2025-03-18 14:45:00'),
    (5038, 1002, 102, 'completed', '2025-05-02 09:30:00'),
    (5005, 1003, 103, 'completed', '2025-03-03 13:00:00'),
    (5024, 1003, 103, 'completed', '2025-04-03 13:00:00'),
    (5010, 1004, 101, 'completed', '2025-03-11 15:15:00'),
    (5016, 1004, 101, 'no_show',   '2025-03-25 15:15:00'),
    (5001, 1005, 104, 'completed', '2025-01-10 08:30:00'),
    (5002, 1005, 104, 'no_show',   '2025-02-05 08:30:00'),
    (5009, 1005, 104, 'completed', '2025-03-01 12:00:00'),
    (5014, 1006, 101, 'completed', '2025-03-20 09:15:00'),
    (5013, 1006, 105, 'completed', '2025-03-20 11:00:00'),
    (5019, 1006, 105, 'completed', '2025-04-01 11:00:00'),
    (5018, 1007, 102, 'completed', '2025-03-28 17:00:00'),
    (5020, 1007, 102, 'cancelled', '2025-04-08 17:00:00'),
    (5027, 1007, 102, 'completed', '2025-04-17 10:30:00'),
    (5055, 1007, 102, 'scheduled', '2025-08-29 10:30:00');
