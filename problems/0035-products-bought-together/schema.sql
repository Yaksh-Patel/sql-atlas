CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    customer_id int NOT NULL,
    status      text NOT NULL
);

CREATE TABLE order_items (
    order_id   int NOT NULL REFERENCES orders (order_id),
    product_id int NOT NULL,
    quantity   int NOT NULL,
    unit_price numeric(10,2) NOT NULL
);
