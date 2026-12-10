-- name: Sample
-- checks: The example from the statement: three tiers starting at unit 10, with an open top tier from unit 100. Lines below the first tier, exactly on a tier's first unit, inside each tier and well into the top tier.
INSERT INTO volume_tiers VALUES
    (1,  10,   49,  5),
    (2,  50,   99, 10),
    (3, 100, NULL, 15);
INSERT INTO trade_lines VALUES
    (5001, 1001, 104,   6, 12.40),
    (5002, 1001, 117,  10,  4.80),
    (5003, 1002, 123,  49,  2.95),
    (5004, 1002, 131,  50,  7.35),
    (5005, 1003, 108,  75,  3.37),
    (5006, 1003, 142, 120, 18.00),
    (5007, 1004, 115,   9,  6.25),
    (5008, 1005, 126, 260,  1.85);
