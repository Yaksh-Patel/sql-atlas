-- name: Promises at the edges of March
-- checks: Promises for 1 and 31 March are in, 29 February and 1 April are out whenever they were delivered; any time on the promised day is on time and 00:00 the day after is late.
INSERT INTO depots VALUES
    (3, 'Fenwick Road'),
    (7, 'Wrenfield');
INSERT INTO shipments VALUES
    (50500, 3, '2024-02-29', '2024-03-01 10:00:00'),
    (50501, 3, '2024-03-01', '2024-03-01 00:00:00'),
    (50502, 3, '2024-03-01', '2024-03-01 17:25:00'),
    (50503, 3, '2024-03-31', '2024-03-31 23:59:59'),
    (50504, 3, '2024-03-31', '2024-04-01 00:00:00'),
    (50505, 3, '2024-04-01', '2024-03-30 15:15:00'),
    (50506, 7, '2024-03-15', '2024-03-15 08:30:00'),
    (50507, 7, '2024-03-31', '2024-04-02 09:45:00'),
    (50508, 7, '2024-04-01', '2024-04-01 12:00:00');
