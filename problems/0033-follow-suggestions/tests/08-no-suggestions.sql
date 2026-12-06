-- name: No account reaches two
-- checks: Every two-step account is followed by only one of the people the user follows (one follow is logged twice), so nobody gets a suggestion and the result is empty.
INSERT INTO follows VALUES
    (4101, 4102, '2024-11-17 15:39:27'),
    (4101, 4103, '2024-11-19 10:15:39'),
    (4102, 4104, '2024-11-22 11:20:16'),
    (4102, 4104, '2024-11-22 11:20:20'),
    (4103, 4105, '2024-11-23 21:23:32'),
    (4104, 4106, '2024-11-26 16:31:53'),
    (4105, 4106, '2024-11-29 23:14:49'),
    (4106, 4101, '2024-12-02 03:35:22'),
    (4107, 4102, '2024-12-04 16:02:54'),
    (4107, 4104, '2024-12-05 10:11:15'),
    (4102, 4108, '2024-12-06 01:12:17');
