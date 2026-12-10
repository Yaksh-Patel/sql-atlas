CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    customer_id int NOT NULL,
    amount      numeric(10,2) NOT NULL,
    ordered_at  timestamp NOT NULL
);

CREATE INDEX orders_customer ON orders (customer_id);
