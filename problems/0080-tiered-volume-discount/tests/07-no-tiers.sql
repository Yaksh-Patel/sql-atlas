-- name: Discounts suspended
-- checks: The tiers table is empty, so every line is at full price with a discount of 0, and every line is still in the result.
INSERT INTO trade_lines VALUES
    (5601, 1601, 108,   3, 14.95),
    (5602, 1601, 115,  60,  2.40),
    (5603, 1602, 124, 150,  1.15),
    (5604, 1603, 139,  12, 33.00);
