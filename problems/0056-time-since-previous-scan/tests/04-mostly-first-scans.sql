-- name: Mostly first scans
-- checks: Parcels scanned once have a NULL gap, not 00:00:00; the one parcel scanned twice has its gap on its second scan, not its first.
INSERT INTO parcel_scans VALUES
    (401, 703001, 1, '2023-09-04 08:00:00'),
    (402, 703002, 1, '2023-09-04 08:01:00'),
    (403, 703003, 3, '2023-09-04 09:30:00'),
    (404, 703004, 5, '2023-09-04 10:12:00'),
    (405, 703002, 6, '2023-09-04 19:41:20'),
    (406, 703005, 8, '2023-09-04 11:00:00'),
    (407, 703006, 8, '2023-09-04 11:00:00');
