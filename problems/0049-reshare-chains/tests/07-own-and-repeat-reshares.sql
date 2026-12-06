-- name: Own and repeated reshares
-- checks: A reshare by the original's author, and a second reshare by the same person, each count like any other reshare.
INSERT INTO posts VALUES
    (600601, 4061, NULL,   '2024-10-21 18:05:33', NULL),
    (600602, 4061, 600601, '2024-10-21 20:44:10', NULL),
    (600603, 4062, 600601, '2024-10-22 07:19:58', NULL),
    (600604, 4062, 600601, '2024-10-23 12:36:25', NULL),
    (600605, 4061, 600603, '2024-10-23 15:50:47', NULL),
    (600606, 4063, 600605, '2024-10-24 09:08:14', NULL),
    (600607, 4062, NULL,   '2024-10-24 11:27:39', NULL);
