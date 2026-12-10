-- A LEFT JOIN LATERAL picks the parcel's previous scan with ORDER BY ... DESC LIMIT 1; the first scan finds nothing, so its gap is NULL.
SELECT s.scan_id,
       s.parcel_id,
       s.scanned_at,
       s.scanned_at - prev.scanned_at AS since_previous
FROM parcel_scans s
LEFT JOIN LATERAL (
    SELECT p.scanned_at
    FROM parcel_scans p
    WHERE p.parcel_id = s.parcel_id
      AND (p.scanned_at < s.scanned_at
           OR (p.scanned_at = s.scanned_at AND p.scan_id < s.scan_id))
    ORDER BY p.scanned_at DESC, p.scan_id DESC
    LIMIT 1
) AS prev ON true;
