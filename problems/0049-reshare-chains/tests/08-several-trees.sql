-- name: Several trees side by side
-- checks: Three originals whose reshares are interleaved in time and inserted out of order: each reshare is counted under its own original only, at the right depth.
INSERT INTO posts VALUES
    (600709, 4079, 600705, '2024-11-12 08:21:44', NULL),
    (600702, 4072, 600701, '2024-11-10 10:14:27', NULL),
    (600711, 4081, 600706, '2024-11-12 19:36:02', NULL),
    (600704, 4074, NULL,   '2024-11-10 13:05:50', NULL),
    (600710, 4080, 600708, '2024-11-12 11:47:19', NULL),
    (600701, 4071, NULL,   '2024-11-10 09:00:00', NULL),
    (600706, 4076, 600703, '2024-11-11 09:28:33', NULL),
    (600712, 4082, 600709, '2024-11-13 07:55:41', NULL),
    (600703, 4073, 600704, '2024-11-10 15:39:08', NULL),
    (600708, 4078, NULL,   '2024-11-11 18:02:56', NULL),
    (600705, 4075, 600702, '2024-11-11 07:16:12', NULL),
    (600707, 4077, 600701, '2024-11-11 12:43:25', NULL);
