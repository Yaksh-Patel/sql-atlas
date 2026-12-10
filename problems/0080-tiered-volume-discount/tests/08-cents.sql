-- name: Rounding the cents
-- checks: Odd percentages (3% and 7%) on prices that don't divide evenly: rounding each band to cents before adding gives a different total from rounding the line's discount once, and a discount of exactly half a cent rounds up.
INSERT INTO volume_tiers VALUES
    (1, 10,   49, 3),
    (2, 50, NULL, 7);
INSERT INTO trade_lines VALUES
    (5701, 1701, 102,  10,  2.50),
    (5702, 1701, 109,  60,  3.37),
    (5703, 1702, 117,  73,  7.99),
    (5704, 1702, 123, 128, 12.45),
    (5705, 1703, 131,  55,  0.85),
    (5706, 1703, 138,  91,  4.63);
