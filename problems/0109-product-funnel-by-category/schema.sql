CREATE TABLE products (
    product_id int PRIMARY KEY,
    name       text NOT NULL,
    category   text,
    list_price numeric(10,2) NOT NULL
);

CREATE TABLE product_events (
    event_id    int PRIMARY KEY,
    product_id  int NOT NULL REFERENCES products (product_id),
    customer_id int,
    event_type  text NOT NULL,
    occurred_at timestamp NOT NULL
);
