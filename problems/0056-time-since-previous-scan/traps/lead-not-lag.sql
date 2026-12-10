-- LEAD instead of LAG: gives the time until the parcel's next scan, so the NULL lands on the last scan instead of the first.
SELECT scan_id,
       parcel_id,
       scanned_at,
       LEAD(scanned_at) OVER (PARTITION BY parcel_id ORDER BY scanned_at, scan_id) - scanned_at AS since_previous
FROM parcel_scans;
