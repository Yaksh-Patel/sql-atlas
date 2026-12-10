CREATE TABLE shipments (
    shipment_id     int PRIMARY KEY,
    origin_depot_id int NOT NULL,
    service         text NOT NULL,
    picked_up_at    timestamp NOT NULL,
    status          text
);
