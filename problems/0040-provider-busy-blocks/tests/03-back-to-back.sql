-- name: Back-to-back appointments
-- checks: Slots that touch (one ends exactly when the next starts) form one block, including when the earlier end comes from a long slot rather than the previous one; a 15-minute gap starts a new block.
INSERT INTO appointments VALUES
    (5200, 1300, 105, 'completed', '2024-09-10 08:00:00', 15),
    (5201, 1301, 105, 'completed', '2024-09-10 08:15:00', 15),
    (5202, 1302, 105, 'completed', '2024-09-10 08:30:00', 30),
    (5203, 1303, 105, 'completed', '2024-09-10 09:00:00', 60),
    (5204, 1304, 105, 'completed', '2024-09-10 10:15:00', 15),
    (5205, 1305, 106, 'completed', '2024-09-10 16:00:00', 60),
    (5206, 1306, 106, 'completed', '2024-09-10 16:15:00', 15),
    (5207, 1307, 106, 'completed', '2024-09-10 17:00:00', 30),
    (5208, 1308, 106, 'completed', '2024-09-11 14:00:00', 45),
    (5209, 1309, 106, 'completed', '2024-09-11 14:45:00', 15);
