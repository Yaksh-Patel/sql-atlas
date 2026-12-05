-- name: Nothing delivered for March yet
-- checks: Every March promise is still in transit and the other deliveries were promised for other months, so the answer is empty.
INSERT INTO depots VALUES
    (1, 'Northgate'),
    (2, 'Harbourside'),
    (3, 'Fenwick Road');
INSERT INTO shipments VALUES
    (50700, 1, '2024-03-27', NULL),
    (50701, 1, '2024-03-29', NULL),
    (50702, 2, '2024-03-30', NULL),
    (50703, 2, '2024-02-26', '2024-02-26 13:40:00'),
    (50704, 3, '2024-04-02', '2024-03-29 10:05:00');
