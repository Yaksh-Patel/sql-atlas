CREATE TABLE shipments (
    shipment_id   int PRIMARY KEY,
    promised_date date NOT NULL,
    delivered_at  timestamp
);
