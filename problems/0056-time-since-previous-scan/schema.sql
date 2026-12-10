CREATE TABLE parcel_scans (
    scan_id     int PRIMARY KEY,
    parcel_id   int NOT NULL,
    location_id int NOT NULL,
    scanned_at  timestamp NOT NULL
);
