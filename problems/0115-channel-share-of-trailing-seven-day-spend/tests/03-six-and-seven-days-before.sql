-- name: Six and seven days before
-- checks: Spend exactly six days before a day counts, spend seven days before does not: 25 and 26 May for 1 June, and 3 and 4 June for 10 June.
INSERT INTO campaigns VALUES
    (21, 'Fern fair', 'search'),
    (22, 'Lawn care', 'social'),
    (23, 'Moss and stone', 'email');

INSERT INTO daily_spend VALUES
    (21, '2025-05-25', 300.00),
    (22, '2025-05-26', 120.00),
    (23, '2025-05-27', 80.00),
    (21, '2025-06-03', 210.00),
    (22, '2025-06-04', 140.00),
    (23, '2025-06-10', 60.00);
