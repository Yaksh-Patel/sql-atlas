-- name: Small cases
-- checks: One lot and one dispatch that takes all of it; a dispatch of a single unit; labels that arrived but were never sent out give no row.
INSERT INTO stock_lots VALUES
    (371, 'TIE-300',  '2025-09-01 09:00:00', 25, 3.15),
    (372, 'LBL-ROLL', '2025-09-01 09:30:00', 10, 4.30),
    (373, 'BOX-M',    '2025-09-01 10:00:00', 80, 0.91);
INSERT INTO stock_dispatches VALUES
    (971, 'TIE-300', 4, '2025-09-02 07:30:00', 25),
    (972, 'BOX-M',   1, '2025-09-03 07:30:00',  1);
