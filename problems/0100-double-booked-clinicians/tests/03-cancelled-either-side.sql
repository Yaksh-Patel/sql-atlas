-- name: Cancelled on either side
-- checks: A cancelled appointment never clashes, whether it has the lower or the higher id of the two; scheduled, completed and no-show appointments all hold their time.
INSERT INTO appointments VALUES
    (5201, 1301, 120, 'cancelled', '2024-11-04 10:00:00', 30),
    (5202, 1302, 120, 'completed', '2024-11-04 10:15:00', 30),
    (5203, 1303, 120, 'completed', '2024-11-04 14:00:00', 30),
    (5204, 1304, 120, 'cancelled', '2024-11-04 14:00:00', 30),
    (5205, 1305, 120, 'cancelled', '2024-11-04 14:15:00', 45),
    (5206, 1306, 121, 'no_show',   '2024-11-05 09:00:00', 45),
    (5207, 1307, 121, 'scheduled', '2024-11-05 09:30:00', 30),
    (5208, 1308, 121, 'cancelled', '2024-11-05 09:15:00', 60),
    (5209, 1309, 121, 'completed', '2024-11-05 15:00:00', 60),
    (5210, 1310, 121, 'cancelled', '2024-11-05 15:30:00', 30);
