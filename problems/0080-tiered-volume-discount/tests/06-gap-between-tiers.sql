-- name: A gap between tiers
-- checks: Tiers cover units 10 to 24 and 50 onwards, so units 25 to 49 get no discount: a 30-unit line and a 49-unit line are discounted on 15 units only, an 80-unit line on 15 + 31.
INSERT INTO volume_tiers VALUES
    (1, 10,   24,  5),
    (2, 50, NULL, 10);
INSERT INTO trade_lines VALUES
    (5501, 1501, 104,  9, 21.00),
    (5502, 1501, 110, 30,  6.40),
    (5503, 1502, 116, 49,  6.40),
    (5504, 1502, 122, 50, 12.85),
    (5505, 1503, 130, 80,  4.10);
