CREATE TABLE products (
    product_id  int PRIMARY KEY,
    name        text NOT NULL,
    category    text NOT NULL,
    supplier_id int NOT NULL,
    list_price  numeric(10,2) NOT NULL
);

CREATE TABLE orders (
    order_id    int PRIMARY KEY,
    customer_id int NOT NULL,
    status      text NOT NULL,
    ordered_at  timestamp NOT NULL
);

CREATE TABLE order_items (
    order_id   int NOT NULL REFERENCES orders (order_id),
    product_id int NOT NULL REFERENCES products (product_id),
    quantity   int NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id)
);
