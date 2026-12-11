-- name: Two bands worth the same
-- checks: On a 39-unit line the 20 units at 5% and the 10 units at 10% come to the same amount; both are added, not counted once.
INSERT INTO volume_tiers VALUES
    (1, 10,   29,  5),
    (2, 30, NULL, 10);
INSERT INTO trade_lines VALUES
    (5901, 1901, 104,  9, 12.00),
    (5902, 1901, 110, 29,  6.50),
    (5903, 1902, 116, 39,  4.00),
    (5904, 1902, 122, 39, 17.35),
    (5905, 1903, 130, 45,  8.20);
