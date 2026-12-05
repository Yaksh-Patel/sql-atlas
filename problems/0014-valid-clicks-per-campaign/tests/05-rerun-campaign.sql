-- name: A re-run campaign with the same name
-- checks: Two campaigns share a name; each is its own row, and the re-run with only bot clicks shows 0.
INSERT INTO campaigns VALUES
    (7, 'Summer sale', 'display', '2024-06-03'),
    (8, 'Summer sale', 'display', '2025-06-02'),
    (9, 'Lawn feed guide', 'video', '2025-06-09');

INSERT INTO clicks VALUES
    (10000, 7, '2024-06-03 12:00:00', false),
    (10001, 7, '2024-06-04 15:10:10', false),
    (10002, 7, '2024-06-05 09:09:09', false),
    (10003, 8, '2025-06-02 04:44:44', true),
    (10004, 8, '2025-06-02 04:44:45', true),
    (10005, 9, '2025-06-09 19:30:21', false);
