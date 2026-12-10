-- Orders the window by scan_id, assuming ids follow time. Scans uploaded late have higher ids, so the previous scan is the wrong one and some gaps come out negative.
SELECT scan_id,
       parcel_id,
       scanned_at,
       scanned_at - LAG(scanned_at) OVER (PARTITION BY parcel_id ORDER BY scan_id) AS since_previous
FROM parcel_scans;
