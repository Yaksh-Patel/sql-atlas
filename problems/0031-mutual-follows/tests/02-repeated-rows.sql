-- name: Repeated follow rows
-- checks: Follows logged two or three times still make one pair, and a one-way follow logged twice is still one-way.
INSERT INTO follows VALUES
    (4011, 4012, '2024-01-10 09:00:00'),
    (4011, 4012, '2024-01-10 09:00:02'),
    (4012, 4011, '2024-01-12 14:22:18'),
    (4013, 4014, '2024-02-01 20:41:05'),
    (4013, 4014, '2024-02-01 20:41:07'),
    (4015, 4016, '2024-03-03 11:16:40'),
    (4016, 4015, '2024-03-04 17:55:29'),
    (4015, 4016, '2024-03-04 18:00:13'),
    (4016, 4015, '2024-03-04 18:00:15');
