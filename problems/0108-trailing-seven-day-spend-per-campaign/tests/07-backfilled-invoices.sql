-- name: Backfilled invoices
-- checks: Rows stored in no particular order (late invoices loaded last, campaigns interleaved): the window must follow spend_date, not the order the rows were loaded in.
INSERT INTO daily_spend VALUES
    (7, '2025-10-20', 135.00),
    (5, '2025-10-09',  72.00),
    (7, '2025-10-14', 160.00),
    (6, '2025-10-11', 340.00),
    (5, '2025-10-03',  64.00),
    (7, '2025-10-17', 118.00),
    (6, '2025-10-04', 355.00),
    (5, '2025-10-12',  58.00),
    (7, '2025-10-11', 142.00),
    (5, '2025-10-06',  81.00),
    (6, '2025-10-09', 300.00),
    (7, '2025-10-21', 150.00),
    (5, '2025-10-01',  77.00),
    (6, '2025-10-16', 365.00),
    (7, '2025-10-12', 127.00);
