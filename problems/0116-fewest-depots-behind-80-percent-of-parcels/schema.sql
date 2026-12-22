CREATE TABLE depot_daily_volumes (
    depot_id    int NOT NULL,
    volume_date date NOT NULL,
    parcels     int NOT NULL CHECK (parcels > 0),
    PRIMARY KEY (depot_id, volume_date)
);
