CREATE TABLE stock_lots (
    lot_id      int PRIMARY KEY,
    item_code   text NOT NULL,
    received_at timestamp NOT NULL,
    quantity    int NOT NULL CHECK (quantity > 0),
    unit_cost   numeric(8,2) NOT NULL CHECK (unit_cost > 0)
);

CREATE TABLE stock_dispatches (
    dispatch_id   int PRIMARY KEY,
    item_code     text NOT NULL,
    depot_id      int NOT NULL,
    dispatched_at timestamp NOT NULL,
    quantity      int NOT NULL CHECK (quantity > 0)
);
