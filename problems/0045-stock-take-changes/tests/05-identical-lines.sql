-- name: Identical lines
-- checks: Two lines with the same code and quantity are two separate boxes and are both added in, whether on one shelf or two.
INSERT INTO previous_count VALUES
    (1, 'A1', 'GLV-03', 50),
    (2, 'A2', 'GLV-03', 50),
    (3, 'B1', 'ICE-70', 12),
    (4, 'B1', 'ICE-70', 12),
    (5, 'C1', 'BND-40', 8);
INSERT INTO latest_count VALUES
    (1, 'A1', 'GLV-03', 100),
    (2, 'B1', 'ICE-70', 12),
    (3, 'B1', 'ICE-70', 12),
    (4, 'B1', 'ICE-70', 12),
    (5, 'C1', 'BND-40', 4),
    (6, 'C2', 'BND-40', 4);
