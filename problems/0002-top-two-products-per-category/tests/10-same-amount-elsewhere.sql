-- name: A third-place revenue that is a top amount elsewhere
-- checks: A product's revenue is compared only inside its own category, even when the same amount is a top-two amount in another one.
INSERT INTO products VALUES
    (100, 'Dutch oven',     'kitchen',  100.00),
    (101, 'Carving board',  'kitchen',   40.00),
    (102, 'Salt cellar',    'kitchen',   20.00),
    (110, 'Clip-on lamp',   'lighting',  30.00),
    (111, 'Fairy lights',   'lighting',  25.00);
INSERT INTO order_items VALUES
    (9101, 100, 1, 100.00),
    (9102, 101, 2,  40.00),
    (9103, 102, 3,  20.00),
    (9104, 110, 2,  30.00),
    (9105, 111, 2,  25.00);
