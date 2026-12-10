-- name: Every edge of every band
-- checks: Different tier edges (12, 24, 48), stored out of order: quantities one below, on, and one above each edge, so a band that is one unit too long or too short shows up.
INSERT INTO volume_tiers VALUES
    (3, 48, NULL, 12),
    (1, 12,   23,  4),
    (2, 24,   47,  8);
INSERT INTO trade_lines VALUES
    (5101, 1101, 102, 11,  9.60),
    (5102, 1101, 106, 12,  9.60),
    (5103, 1102, 111, 13,  5.15),
    (5104, 1102, 119, 23,  5.15),
    (5105, 1103, 124, 24, 14.30),
    (5106, 1103, 128, 25, 14.30),
    (5107, 1104, 133, 47,  3.85),
    (5108, 1104, 137, 48,  3.85),
    (5109, 1105, 140, 49, 22.75);
