-- name: One long chain
-- checks: Eight reshares in a single line, inserted newest first: the walk must reach the bottom, so the total and the longest chain are both 8, not 1 or 2.
INSERT INTO posts VALUES
    (600211, 4038, 600210, '2024-06-05 10:44:02', NULL),
    (600210, 4037, NULL,   '2024-06-05 09:00:00', NULL),
    (600209, 4029, 600208, '2024-06-04 22:51:36', NULL),
    (600208, 4028, 600207, '2024-06-04 18:12:08', NULL),
    (600207, 4027, 600206, '2024-06-04 11:37:45', NULL),
    (600206, 4026, 600205, '2024-06-03 20:05:19', NULL),
    (600205, 4025, 600204, '2024-06-03 13:28:51', NULL),
    (600204, 4024, 600203, '2024-06-02 17:46:30', NULL),
    (600203, 4023, 600202, '2024-06-02 08:09:14', NULL),
    (600202, 4022, 600201, '2024-06-01 15:33:02', NULL),
    (600201, 4021, NULL,   '2024-06-01 09:30:00', NULL);
