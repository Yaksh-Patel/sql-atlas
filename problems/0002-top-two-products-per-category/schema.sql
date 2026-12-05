CREATE TABLE products (
    product_id int PRIMARY KEY,
    name       text NOT NULL,
    category   text NOT NULL,
    list_price numeric(10,2) NOT NULL
);

CREATE TABLE order_items (
    order_id   int NOT NULL,
    product_id int NOT NULL REFERENCES products (product_id),
    quantity   int NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
