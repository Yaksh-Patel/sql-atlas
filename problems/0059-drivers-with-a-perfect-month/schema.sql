CREATE TABLE drivers (
    driver_id     int PRIMARY KEY,
    full_name     text NOT NULL,
    home_depot_id int NOT NULL
);

CREATE TABLE shipments (
    shipment_id   int PRIMARY KEY,
    driver_id     int NOT NULL REFERENCES drivers (driver_id),
    service       text NOT NULL,
    promised_date date NOT NULL,
    delivered_at  timestamp
);
