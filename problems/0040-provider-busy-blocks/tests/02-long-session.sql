-- name: A long session under several short ones
-- checks: A long slot keeps its block open past several shorter slots that start and end inside it, even when there are gaps between those shorter slots; the block ends at the latest end, not the previous slot's end.
INSERT INTO appointments VALUES
    (5106, 1200, 103, 'completed', '2024-07-02 13:00:00', 30),
    (5105, 1201, 103, 'completed', '2024-07-02 11:45:00', 45),
    (5104, 1202, 103, 'completed', '2024-07-02 11:00:00', 15),
    (5103, 1203, 103, 'completed', '2024-07-02 10:00:00', 30),
    (5102, 1204, 103, 'completed', '2024-07-02 09:15:00', 15),
    (5101, 1205, 103, 'completed', '2024-07-02 09:00:00', 180),
    (5107, 1206, 104, 'completed', '2024-07-02 08:00:00', 90),
    (5108, 1207, 104, 'completed', '2024-07-02 08:15:00', 15),
    (5109, 1208, 104, 'completed', '2024-07-02 09:00:00', 15),
    (5110, 1209, 104, 'completed', '2024-07-02 09:45:00', 15);
