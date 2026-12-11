-- name: Followed back in the same second
-- checks: Two users whose follows were logged at the very same second are still a mutual pair; when each follow happened doesn't matter.
INSERT INTO follows VALUES
    (4081, 4082, '2025-05-01 12:00:00'),
    (4082, 4081, '2025-05-01 12:00:00'),
    (4083, 4084, '2025-05-02 08:30:00'),
    (4084, 4083, '2025-05-03 19:45:10'),
    (4085, 4081, '2025-05-01 12:00:00');
