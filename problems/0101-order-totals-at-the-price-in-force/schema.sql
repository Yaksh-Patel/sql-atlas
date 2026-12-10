CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    customer_id int NOT NULL,
    ordered_at  timestamp NOT NULL
);

CREATE TABLE order_items (
    order_id   int NOT NULL,
    product_id int NOT NULL,
    quantity   int NOT NULL,
    PRIMARY KEY (order_id, product_id)
);

CREATE TABLE price_history (
    product_id int NOT NULL,
    price      numeric(10,2) NOT NULL,
    valid_from timestamp NOT NULL,
    valid_to   timestamp,
    PRIMARY KEY (product_id, valid_from)
);
