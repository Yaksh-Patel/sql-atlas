-- name: Two scans at the same moment
-- checks: When two scans of a parcel share a scanned_at, the smaller scan_id comes first and the other gets 00:00:00; a different parcel scanned at that moment doesn't matter.
INSERT INTO parcel_scans VALUES
    (552, 704001, 2, '2025-01-14 09:30:00'),
    (551, 704001, 2, '2025-01-14 09:30:00'),
    (550, 704001, 3, '2025-01-14 06:00:00'),
    (553, 704001, 9, '2025-01-14 15:10:00'),
    (560, 704002, 2, '2025-01-14 09:30:00'),
    (556, 704002, 4, '2025-01-13 18:45:00'),
    (561, 704003, 6, '2025-01-14 11:11:00'),
    (558, 704003, 6, '2025-01-14 11:11:00');
