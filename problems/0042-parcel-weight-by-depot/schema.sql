CREATE TABLE depots (
    depot_id int PRIMARY KEY,
    name     text NOT NULL
);

CREATE TABLE shipments (
    shipment_id     int PRIMARY KEY,
    origin_depot_id int NOT NULL REFERENCES depots (depot_id),
    service         text NOT NULL,
    picked_up_at    timestamp NOT NULL,
    parcels         jsonb NOT NULL
);
