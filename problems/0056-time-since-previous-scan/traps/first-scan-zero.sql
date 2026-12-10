-- COALESCEs the first scan's gap to zero: a first scan shows 00:00:00 instead of NULL, as if it came straight after another scan.
SELECT scan_id,
       parcel_id,
       scanned_at,
       COALESCE(scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id
                                                   ORDER BY scanned_at, scan_id),
                interval '0') AS since_previous
FROM parcel_scans;
