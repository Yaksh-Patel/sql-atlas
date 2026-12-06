-- name: Nothing packed yet
-- checks: Bundles exist but bundle_components is empty: every bundle gets a row with a contents price of 0, and items get none.
INSERT INTO products VALUES
    (100, 'Felt coaster',        'item',    2.20),
    (101, 'Oak serving board',   'item',   24.00),
    (110, 'Housewarming box',    'bundle', 40.00),
    (111, 'Cheese night',        'bundle', 32.00),
    (112, 'Thank-you parcel',    'bundle', 15.00);
