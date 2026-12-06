-- name: A deleted direct reshare
-- checks: When the only direct reshare is deleted, everything beneath it is hidden and the original shows 0 and 0 (it still appears); a second original keeps only its live branch.
INSERT INTO posts VALUES
    (600801, 4091, NULL,   '2025-01-06 08:30:00', NULL),
    (600802, 4092, 600801, '2025-01-06 09:44:18', '2025-01-08 10:00:00'),
    (600803, 4093, 600802, '2025-01-06 13:02:37', NULL),
    (600804, 4094, 600803, '2025-01-07 07:25:51', NULL),
    (600805, 4095, NULL,   '2025-01-07 10:10:10', NULL),
    (600806, 4096, 600805, '2025-01-07 11:33:46', '2025-01-09 16:45:00'),
    (600807, 4097, 600805, '2025-01-07 12:58:03', NULL),
    (600808, 4098, 600806, '2025-01-07 15:21:29', NULL),
    (600809, 4099, 600808, '2025-01-08 08:47:14', NULL);
