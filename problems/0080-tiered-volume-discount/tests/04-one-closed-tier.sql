-- name: A single closed tier
-- checks: The only tier is 6% on units 25 to 74, with nothing above it: a 200-unit line is discounted on 50 units, and units from 75 on are full price.
INSERT INTO volume_tiers VALUES
    (1, 25, 74, 6);
INSERT INTO trade_lines VALUES
    (5301, 1301, 105,  24, 16.50),
    (5302, 1301, 112,  25, 16.50),
    (5303, 1302, 118,  74,  6.80),
    (5304, 1302, 125,  75,  6.80),
    (5305, 1303, 132, 200,  2.65);
