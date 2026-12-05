-- name: Identical durations
-- checks: Several plays of exactly the same length: the median is that value, but the 90th percentile still interpolates towards the longer play.
INSERT INTO titles VALUES
    (590, 'Glass Orchard', 'comedy'),
    (591, 'River Moth',    'thriller');

INSERT INTO plays VALUES
    (120, 1, 590, 1200),
    (121, 2, 590, 1800),
    (122, 3, 590, 1200),
    (123, 4, 590, 1200),
    (124, 5, 591, 2500),
    (125, 6, 591, 2500),
    (126, 7, 591, 2500),
    (127, 8, 591, 2500),
    (128, 9, 591, 2500),
    (129, 1, 591, 5000);
