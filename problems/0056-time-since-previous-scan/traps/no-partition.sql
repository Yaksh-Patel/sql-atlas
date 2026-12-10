-- LAG without PARTITION BY: the previous row in time can belong to another parcel, so the gap is measured from someone else's scan.
SELECT scan_id,
       parcel_id,
       scanned_at,
       scanned_at - LAG(scanned_at) OVER (ORDER BY scanned_at, scan_id) AS since_previous
FROM parcel_scans;
