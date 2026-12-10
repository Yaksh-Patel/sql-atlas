-- Returns the gap as a number of seconds (EXTRACT(EPOCH FROM ...)) instead of an interval.
SELECT scan_id,
       parcel_id,
       scanned_at,
       EXTRACT(EPOCH FROM scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id
                                                              ORDER BY scanned_at, scan_id)) AS since_previous
FROM parcel_scans;
