-- Uses AGE() for the gap: it folds 30 or more days into months ('1 mon 9 days ...'), which is not what subtracting the timestamps gives.
SELECT scan_id,
       parcel_id,
       scanned_at,
       AGE(scanned_at, LAG(scanned_at) OVER (PARTITION BY parcel_id
                                             ORDER BY scanned_at, scan_id)) AS since_previous
FROM parcel_scans;
