SELECT scan_id,
       parcel_id,
       scanned_at,
       scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id
                                          ORDER BY scanned_at, scan_id) AS since_previous
FROM parcel_scans;
