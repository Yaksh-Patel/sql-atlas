-- name: A single open-ended tier
-- checks: The only tier is 10% from unit 20 with no upper limit: units 1 to 19 of every line are full price, and a 340-unit line gets the discount on 321 units, not all 340.
INSERT INTO volume_tiers VALUES
    (1, 20, NULL, 10);
INSERT INTO trade_lines VALUES
    (5201, 1201, 103,   5, 11.20),
    (5202, 1201, 109,  19,  4.45),
    (5203, 1202, 114,  20,  4.45),
    (5204, 1202, 121,  21,  8.90),
    (5205, 1203, 127, 100,  2.35),
    (5206, 1204, 135, 340,  0.95);
