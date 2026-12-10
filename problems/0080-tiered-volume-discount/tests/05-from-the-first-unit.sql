-- name: Tiers from the first unit
-- checks: A gap-free set of tiers starting at unit 1 (2%, then 6% from unit 5, then 9% from unit 20), so every line has some discount, including a single-unit line.
INSERT INTO volume_tiers VALUES
    (1,  1,    4, 2),
    (2,  5,   19, 6),
    (3, 20, NULL, 9);
INSERT INTO trade_lines VALUES
    (5401, 1401, 101,  1, 48.00),
    (5402, 1401, 107,  4, 13.75),
    (5403, 1402, 113,  5, 13.75),
    (5404, 1402, 120, 19,  7.20),
    (5405, 1403, 129, 20,  7.20),
    (5406, 1403, 136, 64,  3.15);
