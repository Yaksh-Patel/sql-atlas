-- name: Nobody reshared anything
-- checks: Originals with no reshares still appear, with 0 reshares and a longest chain of 0 (not 1); the deleted original doesn't appear.
INSERT INTO posts VALUES
    (600101, 4021, NULL, '2024-05-11 07:03:41', NULL),
    (600102, 4022, NULL, '2024-05-11 12:48:09', NULL),
    (600103, 4021, NULL, '2024-05-12 19:20:55', '2024-05-13 08:30:00'),
    (600104, 4023, NULL, '2024-05-14 21:14:32', NULL);
