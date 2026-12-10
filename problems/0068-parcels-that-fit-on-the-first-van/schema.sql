CREATE TABLE loading_queue (
    parcel_id  int PRIMARY KEY,
    depot_id   int NOT NULL,
    queued_at  timestamp NOT NULL,
    weight_kg  numeric(5,2) NOT NULL CHECK (weight_kg > 0)
);
