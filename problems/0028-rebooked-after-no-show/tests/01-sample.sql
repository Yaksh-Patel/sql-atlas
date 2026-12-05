-- name: Sample
-- checks: The example from the statement: a missed appointment rebooked twice, a visit to a different clinician, a follow-up three weeks later, a cancelled rebooking and a no-show that is itself rebooked.
INSERT INTO appointments VALUES
    (5000, 1001, 100, 'no_show',   '2025-03-03 09:00:00'),
    (5001, 1001, 100, 'completed', '2025-03-10 09:30:00'),
    (5002, 1001, 100, 'completed', '2025-03-14 10:00:00'),
    (5003, 1002, 101, 'no_show',   '2025-03-04 14:00:00'),
    (5004, 1002, 102, 'completed', '2025-03-06 11:00:00'),
    (5005, 1002, 101, 'completed', '2025-03-25 14:00:00'),
    (5006, 1003, 100, 'completed', '2025-03-01 10:15:00'),
    (5007, 1003, 100, 'no_show',   '2025-03-05 10:15:00'),
    (5008, 1003, 100, 'no_show',   '2025-03-19 10:15:00'),
    (5009, 1003, 100, 'completed', '2025-03-26 10:15:00'),
    (5010, 1004, 102, 'no_show',   '2025-03-06 16:30:00'),
    (5011, 1005, 101, 'no_show',   '2025-03-07 08:45:00'),
    (5012, 1005, 101, 'cancelled', '2025-03-10 08:45:00'),
    (5013, 1005, 101, 'completed', '2025-03-12 09:00:00'),
    (5014, 1006, 102, 'completed', '2025-03-11 13:00:00'),
    (5015, 1006, 102, 'scheduled', '2025-03-31 13:00:00');
