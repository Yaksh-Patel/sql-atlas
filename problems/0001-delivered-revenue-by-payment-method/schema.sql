CREATE TABLE orders (
    order_id       int PRIMARY KEY,
    customer_id    int NOT NULL,
    status         text NOT NULL,
    payment_method text,
    amount         numeric(10,2) NOT NULL,
    ordered_at     timestamp NOT NULL
);
