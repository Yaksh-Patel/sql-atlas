-- name: New and retired items
-- checks: Items on only one count are added (on the latest only) or removed (on the previous only), with NULL for the count they are missing from; nothing else changed.
INSERT INTO previous_count VALUES
    (1, 'A1', 'GLV-01', 14),
    (2, 'A2', 'PHY-12', 3),
    (3, 'B1', 'BND-40', 22),
    (4, 'B2', 'BND-40', 6);
INSERT INTO latest_count VALUES
    (1, 'A1', 'GLV-01', 14),
    (2, 'C1', 'DEN-05', 40),
    (3, 'C2', 'DEN-06 ', 2),
    (4, 'C3', 'ice-70', 0);
