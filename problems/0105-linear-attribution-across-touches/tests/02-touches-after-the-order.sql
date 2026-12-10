-- name: Touches after the order
-- checks: Shoppers who kept clicking ads and emails after they bought; those later touches belong to no order, and a touch at the very second of the order still counts.
INSERT INTO touches VALUES
    (900101, 1101, 'search',  '2025-05-02 09:00:00'),
    (900102, 1101, 'email',   '2025-05-04 18:00:00'),
    (900103, 1101, 'email',   '2025-05-06 18:00:00'),
    (900104, 1101, 'social',  '2025-05-07 21:00:00'),
    (900105, 1102, 'display', '2025-05-10 11:11:11'),
    (900106, 1102, 'video',   '2025-05-10 11:20:00'),
    (900107, 1102, 'video',   '2025-05-12 08:00:00');

INSERT INTO orders VALUES
    (80101, 1101, '2025-05-03 10:00:00', 50.00),
    (80102, 1102, '2025-05-10 11:11:11', 22.40);
