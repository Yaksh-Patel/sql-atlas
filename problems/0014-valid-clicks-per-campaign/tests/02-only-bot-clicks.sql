-- name: A campaign clicked only by bots
-- checks: A campaign whose every click is flagged as a bot still appears, with 0 clicks.
INSERT INTO campaigns VALUES
    (1, 'Autumn bulbs',      'search',  '2024-09-02'),
    (2, 'Compost bin offer', 'display', '2024-09-09'),
    (3, 'Bulb planting how-to', 'video', '2024-09-16');

INSERT INTO clicks VALUES
    (10000, 1, '2024-09-02 10:00:00', false),
    (10001, 1, '2024-09-03 11:20:31', false),
    (10002, 2, '2024-09-09 02:14:09', true),
    (10003, 2, '2024-09-09 02:14:11', true),
    (10004, 2, '2024-09-09 02:14:13', true),
    (10005, 3, '2024-09-16 18:05:44', false),
    (10006, 3, '2024-09-17 07:40:12', true);
