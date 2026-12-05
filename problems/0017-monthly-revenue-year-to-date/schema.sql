CREATE TABLE orders (
    order_id   int PRIMARY KEY,
    status     text NOT NULL,
    amount     numeric(10,2) NOT NULL,
    ordered_at timestamp NOT NULL
);
