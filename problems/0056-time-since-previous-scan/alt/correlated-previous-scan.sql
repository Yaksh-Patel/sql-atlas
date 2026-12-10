-- No window: a correlated subquery finds the latest earlier scan of the same parcel, comparing (scanned_at, scan_id) as a pair so that same-moment scans are ordered by id.
SELECT s.scan_id,
       s.parcel_id,
       s.scanned_at,
       s.scanned_at - (SELECT MAX(p.scanned_at)
                       FROM parcel_scans p
                       WHERE p.parcel_id = s.parcel_id
                         AND (p.scanned_at, p.scan_id) < (s.scanned_at, s.scan_id)) AS since_previous
FROM parcel_scans s;
