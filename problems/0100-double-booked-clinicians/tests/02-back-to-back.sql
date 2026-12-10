-- name: Back to back
-- checks: A slot that ends exactly when the next one starts is not a clash, however long either slot is; a 15-minute overlap in the same diary is.
INSERT INTO appointments VALUES
    (5101, 1201, 110, 'completed', '2024-06-11 08:00:00', 30),
    (5102, 1202, 110, 'completed', '2024-06-11 08:30:00', 15),
    (5103, 1203, 110, 'completed', '2024-06-11 08:45:00', 60),
    (5104, 1204, 110, 'completed', '2024-06-11 09:30:00', 30),
    (5105, 1205, 110, 'completed', '2024-06-11 10:00:00', 120),
    (5106, 1206, 111, 'completed', '2024-06-11 13:00:00', 240),
    (5107, 1207, 111, 'completed', '2024-06-11 17:00:00', 15),
    (5108, 1208, 111, 'completed', '2024-06-11 12:45:00', 15),
    (5109, 1209, 111, 'completed', '2024-06-11 16:30:00', 45);
