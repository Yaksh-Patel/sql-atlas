-- name: Several campaigns before buying
-- checks: A visitor who clicked several campaigns, some more than once, is credited to the last one only, and the order is counted once.
INSERT INTO clicks VALUES
    (10020, 1, 1010, '2025-03-02 08:15:00', false),
    (10021, 2, 1010, '2025-03-03 12:40:22', false),
    (10022, 1, 1010, '2025-03-04 19:05:10', false),
    (10023, 3, 1010, '2025-03-06 07:55:48', false),
    (10024, 3, 1011, '2025-03-01 10:00:00', false),
    (10025, 2, 1011, '2025-03-02 10:00:00', false),
    (10026, 3, 1011, '2025-03-02 10:30:00', false),
    (10027, 1, 1011, '2025-03-05 21:12:34', false),
    (10028, 2, 1012, '2025-03-04 13:00:00', false),
    (10029, 2, 1012, '2025-03-05 13:00:00', false);

INSERT INTO orders VALUES
    (80020, 1010, '2025-03-06 08:20:15', 129.00),
    (80021, 1011, '2025-03-06 09:00:00',  47.80),
    (80022, 1012, '2025-03-05 13:30:00',  22.40);
