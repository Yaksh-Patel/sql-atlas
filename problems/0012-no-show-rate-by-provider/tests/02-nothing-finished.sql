-- name: A provider with nothing finished
-- checks: A provider whose appointments are all cancelled or still scheduled has no rate and is left out (not shown as 0 or NULL).
INSERT INTO appointments VALUES
    (5000, 1020, 100, 'completed', '2024-06-03 09:00:00'),
    (5001, 1021, 100, 'no_show',   '2024-06-03 09:45:00'),
    (5002, 1022, 100, 'completed', '2024-06-04 10:30:00'),
    (5003, 1023, 100, 'completed', '2024-06-05 11:15:00'),
    (5004, 1024, 101, 'cancelled', '2024-06-03 14:00:00'),
    (5005, 1025, 101, 'cancelled', '2024-06-04 14:00:00'),
    (5006, 1026, 101, 'scheduled', '2024-07-01 14:00:00'),
    (5007, 1027, 102, 'no_show',   '2024-06-06 08:15:00'),
    (5008, 1028, 102, 'completed', '2024-06-07 08:15:00');
